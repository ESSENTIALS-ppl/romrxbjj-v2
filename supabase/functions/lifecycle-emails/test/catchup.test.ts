// B catch-up emails + A scoped backfill (2026-11-30, BUILD ONLY). Windows, dedupe, cap, spacing, opt-out skips, switches, copy.
import { assert, assertEquals, assertFalse } from "jsr:@std/assert@1";
import { BACKFILL, type Candidate, explicitOn, KINDS, type Kind, planKind } from "../source/logic.ts";
import { type Deps, handle } from "../source/handler.ts";
import {
  buildCatchupEmail, CAP_PREFIXES, CATCHUP_COPY, CATCHUP_KINDS, type CatchupCandidate, LONG_LAPSED_DAYS, planCatchups, RETEST_OVERDUE_DAYS, type SendRow,
} from "../source/catchup.ts";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { verifyUnsubToken } from "../_shared/unsub_token.ts";

const U = "21111111-1111-4111-8111-111111111111";
const SECRET = "s".repeat(40);
const NOW = new Date("2026-12-01T12:30:00Z"); // 7:30 AM ET, Tuesday Dec 1 2026
type Pref = NonNullable<Candidate["pref"]>;
/** Default-on user with NO opt-in markers, only the A backfill markers (the state after migration 20261130210000). */
const backfilled = (): Pref => ({
  user_id: U, reminder_time: "07:00", timezone: "America/New_York", retest_reminders: true, email_reminders: true, weekly_digest: false,
  created_at: "2026-05-01T00:00:00Z", updated_at: "2026-05-01T00:00:00Z", retest_opt_in_at: null, protocol_opt_in_at: null, digest_opt_in_at: null,
  retest_backfill_at: "2026-12-01T00:00:00Z", lapsed_backfill_at: "2026-12-01T00:00:00Z",
});
function cand(over: Partial<CatchupCandidate> = {}): CatchupCandidate {
  return {
    user_id: U, email: "user@example.com", full_name: "Alex Rider", active_sport: "general", marketing_opt_out: false, deletion_requested: false,
    pref: backfilled(), latest_assessment: { id: "a-old", assessed_at: "2026-06-10T21:43:50Z" }, latest_score: 70, previous_score: null,
    session_dates: [], has_protocol: true, last_sign_in_at: "2026-06-10T21:49:29Z", last_app_event_at: null, activity_read_failed: false,
    base_status: "active", is_test: false, updates_opt_out: false, history: [], ...over,
  };
}
const ALL = { all: true, canary: new Set<string>() };
const kindsDue = (c: CatchupCandidate, now = NOW, kinds = CATCHUP_KINDS) => planCatchups(now, [c], { ...ALL, kinds }).due.map((d) => d.kind);
const skipOf = (c: CatchupCandidate, k: "retest_overdue" | "long_lapsed", now = NOW) => Object.keys(planCatchups(now, [c], { ...ALL, kinds: [k] }).skipped[k]);
const daysAgo = (n: number, from = NOW) => new Date(from.getTime() - n * 86400000).toISOString();

// ---------- A: the backfill markers switch on ONLY retest and lapsed ----------
Deno.test("A scope: backfill markers count only for retest and lapsed; protocol, digest, check7, check14 still need the user's own opt-in", () => {
  assertEquals(BACKFILL, { retest: "retest_backfill_at", lapsed: "lapsed_backfill_at" });
  const p = { ...backfilled(), weekly_digest: true };
  const on = KINDS.filter((k) => explicitOn(p, k));
  assertEquals(on, ["retest", "lapsed"]);
  // planKind agrees: a backfilled user gets no protocol-day email even on a plan day with no session
  const protocol = planKind("protocol", NOW, [cand()], { ...ALL, quickCheckOn: true });
  assertEquals([protocol.due.length, protocol.skipped.not_explicit], [0, 1]);
  for (const k of ["digest", "check7", "check14"] as Kind[]) assertFalse(explicitOn(p, k), k);
});
Deno.test("A scope: a backfill marker never beats an OFF toggle, and a bad marker is ignored", () => {
  assertFalse(explicitOn({ ...backfilled(), retest_reminders: false }, "retest"));
  assertFalse(explicitOn({ ...backfilled(), email_reminders: false }, "lapsed"));
  assertFalse(explicitOn({ ...backfilled(), retest_backfill_at: "junk" }, "retest"));
  assertFalse(explicitOn({ ...backfilled(), lapsed_backfill_at: null }, "lapsed"));
  // the user's own marker still works exactly as live v14
  assert(explicitOn({ ...backfilled(), retest_backfill_at: null, retest_opt_in_at: "2026-11-16T00:00:00Z" }, "retest"));
});
Deno.test("A scope: without the migration (columns absent) nothing changes from live v14", () => {
  const p = { ...backfilled() } as Record<string, unknown>;
  delete p.retest_backfill_at; delete p.lapsed_backfill_at;
  assertEquals(KINDS.filter((k) => explicitOn(p as unknown as Pref, k)), []);
});

// ---------- C1 retest_overdue window ----------
Deno.test("C1 window: day 48.9 is the live retest's (no C1); day 49 and later is C1", () => {
  const at = (d: number) => cand({ latest_assessment: { id: "a1", assessed_at: daysAgo(d) }, has_protocol: false });
  assertEquals(RETEST_OVERDUE_DAYS, 49);
  assertEquals(kindsDue(at(48.9)), []);
  assertEquals(kindsDue(at(49)), ["retest_overdue"]);
  assertEquals(kindsDue(at(200)), ["retest_overdue"]);
  assertEquals(skipOf(at(34), "retest_overdue"), ["not_due"]);
  // the live retest owns days 42-48 for the same assessment
  const live = planKind("retest", NOW, [at(45)], { ...ALL });
  assertEquals(live.due.length, 1);
  assertEquals(kindsDue(at(45)), []);
});
Deno.test("C1 dedupe: never after the live retest for that assessment, and once per person ever", () => {
  const c = (h: SendRow[]) => cand({ latest_assessment: { id: "a1", assessed_at: daysAgo(60) }, has_protocol: false, history: h });
  assertEquals(skipOf(c([{ email_id: "lc-retest-a1", sent_at: daysAgo(15) }]), "retest_overdue"), ["live_already_sent"]);
  assertEquals(kindsDue(c([{ email_id: "lc-retest-a0", sent_at: daysAgo(120) }])), ["retest_overdue"], "a retest for an OLDER assessment does not block");
  assertEquals(skipOf(c([{ email_id: "lc-retestoverdue", sent_at: daysAgo(300) }]), "retest_overdue"), ["already_sent"]);
  assertEquals(skipOf(cand({ latest_assessment: null }), "retest_overdue"), ["no_assessment"]);
});

// ---------- C2 long_lapsed window ----------
Deno.test("C2 window: quiet days 14-17 belong to the live lapsed email; day 18 and later is C2", () => {
  assertEquals(LONG_LAPSED_DAYS, 18);
  const quiet = (d: number) => cand({ latest_assessment: { id: "a1", assessed_at: "2026-11-01T15:00:00Z" }, last_sign_in_at: null, session_dates: [], last_app_event_at: daysAgo(d), history: [{ email_id: "lc-retestoverdue", sent_at: daysAgo(400) }] });
  assertEquals(skipOf(quiet(17), "long_lapsed"), ["not_due"]);
  assertEquals(kindsDue(quiet(18), NOW, ["long_lapsed"]), ["long_lapsed"]);
  assertEquals(kindsDue(quiet(150), NOW, ["long_lapsed"]), ["long_lapsed"]);
  // same quiet definition as live: a recent sign-in, session or web event resets it
  assertEquals(skipOf(cand({ last_sign_in_at: daysAgo(3) }), "long_lapsed"), ["not_due"]);
  assertEquals(skipOf(cand({ session_dates: [daysAgo(5).slice(0, 10)] }), "long_lapsed"), ["not_due"]);
  assertEquals(skipOf(cand({ activity_read_failed: true }), "long_lapsed"), ["activity_unknown"]);
  assertEquals(skipOf(cand({ has_protocol: false }), "long_lapsed"), ["no_protocol"]);
});
Deno.test("C2 dedupe: once per person ever; not after the live lapsed for the same quiet stretch", () => {
  const base = { latest_assessment: { id: "a1", assessed_at: "2026-06-10T21:43:50Z" }, last_sign_in_at: null, last_app_event_at: null };
  assertEquals(skipOf(cand({ ...base, history: [{ email_id: "lc-longlapsed", sent_at: daysAgo(200) }] }), "long_lapsed"), ["already_sent"]);
  assertEquals(skipOf(cand({ ...base, history: [{ email_id: "lc-lapsed-2026-06-10", sent_at: "2026-06-24T12:00:00Z" }] }), "long_lapsed"), ["live_already_sent"]);
  // live lapsed id dated from the assessment, but quiet measured from a later web event (dry-run user #1 shape): still the same stretch
  const web = { latest_assessment: { id: "a1", assessed_at: "2026-10-28T16:53:27Z" }, last_sign_in_at: "2026-10-28T16:57:18Z", last_app_event_at: "2026-11-19T13:03:49Z" };
  assertEquals(skipOf(cand({ ...web, history: [{ email_id: "lc-lapsed-2026-10-28", sent_at: "2026-12-03T12:30:00Z" }] }), "long_lapsed", new Date("2026-12-07T12:30:00Z")), ["live_already_sent"]);
  // a live lapsed from an EARLIER stretch does not block
  assertEquals(kindsDue(cand({ ...base, latest_assessment: { id: "a1", assessed_at: "2026-06-10T21:43:50Z" }, history: [{ email_id: "lc-lapsed-2026-03-01", sent_at: "2026-03-15T12:00:00Z" }, { email_id: "lc-retestoverdue", sent_at: daysAgo(100) }] })), ["long_lapsed"]);
});

// ---------- cap and spacing ----------
Deno.test("cap: 2 capped emails in the last 30 days blocks a catch-up; service reminders never count", () => {
  const c = (h: SendRow[]) => cand({ has_protocol: false, history: h });
  assertEquals(skipOf(c([{ email_id: "winback-a", sent_at: daysAgo(20) }, { email_id: "lc-winback-b", sent_at: daysAgo(10) }]), "retest_overdue"), ["cap_reached"]);
  assertEquals(kindsDue(c([{ email_id: "winback-a", sent_at: daysAgo(31) }, { email_id: "winback-b", sent_at: daysAgo(10) }])), ["retest_overdue"], "one inside 30 days is under the cap");
  const service: SendRow[] = ["lc-retest-a0", "lc-lapsed-2026-11-01", "lc-protocol-2026-11-30", "lc-check7-a0", "lc-check14-a0", "lc-digest-2026-11-29", "checkin-d3-email-a0"]
    .map((email_id) => ({ email_id, sent_at: daysAgo(1) }));
  // service kinds are not counted (and are not inside the 7-day spacing either)
  assertEquals(kindsDue(c(service.filter((r) => !r.email_id.startsWith("lc-retest-")))), ["retest_overdue"]);
  assertEquals(CAP_PREFIXES.includes("lc-retest"), false);
});
Deno.test("spacing: one catch-up per person per run (C1 first), the other no sooner than 7 days after", () => {
  const both = cand({ latest_assessment: { id: "a1", assessed_at: "2026-06-10T21:43:50Z" } });
  const run1 = planCatchups(NOW, [both], ALL);
  assertEquals(run1.due.map((d) => d.kind), ["retest_overdue"]);
  assertEquals(run1.skipped.long_lapsed, { one_per_run: 1 });
  const after = (days: number) => cand({ latest_assessment: both.latest_assessment, history: [{ email_id: "lc-retestoverdue", sent_at: daysAgo(days) }] });
  assertEquals(skipOf(after(6), "long_lapsed"), ["too_soon"]);
  assertEquals(kindsDue(after(7)), ["long_lapsed"]);
  // and a third would be over the cap: 2 capped in 30 days
  assertEquals(skipOf(cand({ history: [{ email_id: "lc-retestoverdue", sent_at: daysAgo(20) }, { email_id: "winback-x", sent_at: daysAgo(8) }] }), "long_lapsed"), ["cap_reached"]);
});

// ---------- opt-out and safety skips ----------
Deno.test("skips: updates_opt_out, marketing_opt_out, toggle off, no marker, deletion, test, no email, not Base, unread facts", () => {
  const k = "retest_overdue" as const;
  const c = (o: Partial<CatchupCandidate>) => cand({ has_protocol: false, ...o });
  assertEquals(skipOf(c({ updates_opt_out: true }), k), ["updates_opt_out"]);
  assertEquals(skipOf(c({ updates_opt_out: null }), k), ["updates_unknown"], "column missing or read failed: fail closed");
  assertEquals(skipOf(c({ marketing_opt_out: true }), k), ["marketing_opt_out"]);
  assertEquals(skipOf(c({ pref: { ...backfilled(), retest_reminders: false } }), k), ["toggle_off"]);
  assertEquals(skipOf(c({ pref: { ...backfilled(), retest_backfill_at: null } }), k), ["not_explicit"]);
  assertEquals(skipOf(c({ deletion_requested: true }), k), ["deletion_requested"]);
  assertEquals(skipOf(c({ is_test: true }), k), ["test_account"]);
  assertEquals(skipOf(c({ is_test: null }), k), ["test_account"], "unknown test status: fail closed");
  assertEquals(skipOf(c({ user_id: "7c71e421-0000-4000-8000-000000000000" }), k), ["test_account"]);
  assertEquals(skipOf(c({ email: null }), k), ["no_email"]);
  assertEquals(skipOf(c({ base_status: "inactive" }), k), ["not_base_active"]);
  assertEquals(skipOf(c({ history: null }), k), ["history_unknown"]);
  assertEquals(planCatchups(NOW, [c({})], { all: false, canary: new Set() }).skipped[k], { not_canary: 1 });
});
Deno.test("send time: the user's reminder hour, in their timezone, for the same 3-hour window as live", () => {
  const c = (rt: string, tz: string) => cand({ has_protocol: false, pref: { ...backfilled(), reminder_time: rt, timezone: tz } });
  assertEquals(kindsDue(c("07:00", "America/New_York"), new Date("2026-12-01T11:59:00Z")), [], "6:59 AM ET");
  assertEquals(kindsDue(c("07:00", "America/New_York"), new Date("2026-12-01T12:30:00Z")), ["retest_overdue"]);
  assertEquals(kindsDue(c("07:00", "America/New_York"), new Date("2026-12-01T15:00:00Z")), [], "10 AM ET is past the window");
  assertEquals(kindsDue(c("08:00", "America/Los_Angeles"), new Date("2026-12-01T16:30:00Z")), ["retest_overdue"], "8:30 AM PT");
});

// ---------- handler: switches, updates-only token, counts only ----------
function deps(env: Record<string, string>, cands: Candidate[]) {
  const log = { sends: [] as { from: string; subject: string; headers: Record<string, string>; html: string; text: string }[], claims: [] as string[] };
  const d: Deps = {
    env: (k) => env[k], cronOk: () => Promise.resolve(true), now: () => NOW, load: () => Promise.resolve(cands),
    claim: (_u, id) => { log.claims.push(id); return Promise.resolve(true); }, release: () => Promise.resolve(),
    send: (p) => { log.sends.push(p as never); return Promise.resolve(true); },
  };
  return { d, log };
}
const MASTER = { LIFECYCLE_EMAILS_SEND: "on", LIFECYCLE_AUDIENCE: "all", UNSUBSCRIBE_HMAC_SECRET: SECRET };
const post = (d: Deps, q = "") => handle(new Request(`https://x.test/lifecycle-emails${q}`, { method: "POST" }), d).then((r) => r.json());
Deno.test("switches: each catch-up has its own switch, OFF by default; OFF = counted, never sent", async () => {
  const c = cand({ has_protocol: false });
  const off = deps(MASTER, [c]);
  const b = await post(off.d);
  assertEquals(b.catchup.retest_overdue, { switch_on: false, due: 1, sent: 0, already: 0, failed: 0 });
  assertEquals([off.log.sends.length, off.log.claims.length], [0, 0]);
  for (const v of ["ON", "true", "1", " on", ""]) {
    const x = deps({ ...MASTER, RETEST_OVERDUE_SEND: v }, [c]);
    await post(x.d);
    assertEquals(x.log.sends.length, 0, `RETEST_OVERDUE_SEND=${JSON.stringify(v)}`);
  }
  // C2's switch does not send C1
  const wrong = deps({ ...MASTER, LONG_LAPSED_SEND: "on" }, [c]);
  await post(wrong.d);
  assertEquals(wrong.log.sends.length, 0);
  // master off = dry run, counts only, no addresses
  const dry = deps({ RETEST_OVERDUE_SEND: "on", LIFECYCLE_AUDIENCE: "all", UNSUBSCRIBE_HMAC_SECRET: SECRET }, [c]);
  const db = await post(dry.d);
  assertEquals([db.dry_run, db.catchup.retest_overdue.due_count, dry.log.sends.length], [true, 1, 0]);
  assertFalse(JSON.stringify(db.catchup).includes("@"));
});
Deno.test("send: switch on sends once with the updates-only token, ROMRx sender, claim id lc-retestoverdue", async () => {
  const x = deps({ ...MASTER, RETEST_OVERDUE_SEND: "on" }, [cand({ has_protocol: false })]);
  const b = await post(x.d);
  assertEquals(b.catchup.retest_overdue.sent, 1);
  assertEquals(x.log.claims, ["lc-retestoverdue"]);
  const s = x.log.sends[0];
  assertEquals([s.from, s.subject], ["ROMRx <hello@romrx.io>", "Your 6-week retest is due"]);
  const head = decodeURIComponent(/\?t=([^&>]+)/.exec(s.headers["List-Unsubscribe"])![1]);
  assertEquals(await verifyUnsubToken(SECRET, head), { userId: U, scope: "updates" });
  const foot = decodeURIComponent(/Unsubscribe or adjust email settings here \(https:\/\/romrx\.io\/app\/unsubscribe\?t=([^)\s]+)\)/.exec(s.text)![1]);
  assertEquals((await verifyUnsubToken(SECRET, foot))?.scope, "updates");
  assertFalse(s.text.includes("Turn off all ROMRx emails"), "no all-off link: the opt-out never kills reminders");
});
Deno.test("send: no signing secret = no catch-up (fail closed)", async () => {
  const x = deps({ LIFECYCLE_EMAILS_SEND: "on", LIFECYCLE_AUDIENCE: "all", RETEST_OVERDUE_SEND: "on" }, [cand({ has_protocol: false })]);
  const b = await post(x.d);
  assertEquals([b.catchup.retest_overdue.failed, x.log.sends.length], [1, 0]);
});
Deno.test("handler: live kinds are unchanged by the catch-ups (same results keys)", async () => {
  const x = deps(MASTER, []);
  const b = await post(x.d);
  assertEquals(Object.keys(b.results), [...KINDS]);
  assertEquals(Object.keys(b.catchup), [...CATCHUP_KINDS]);
  const only = await post(deps(MASTER, []).d, "?kind=protocol");
  assertEquals([Object.keys(only.results), Object.keys(only.catchup)], [["protocol"], []]);
});

// ---------- copy: Grant rewrites v1 (ef8908f8) word for word ----------
const FOOT = `Unsubscribe or adjust email settings here (https://romrx.io/app/unsubscribe?t={token})
ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774`;
const FOOT_HTML = (u: string) => `<a href="${u}" style="color:#008080;">Unsubscribe or adjust email settings here</a><br />ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774</p>`;
const EXPECT_C1 = `Hi Alex,

It's been more than 6 weeks since your last ROMRx assessment, which means it's retest time.

This is the fun part. You get to see what changed in each area, right next to where you started.

No need to do it all at once. Your retest saves as you go, and you can finish on any device within 48 hours.

Start your retest: https://romrx.io/app

Let's see what you've got.
The ROMRx team

${FOOT}`;
const EXPECT_C2 = `Hi Alex,

Your ROMRx plan is right where you left it.

Short on time or ready for more? Pick Quick, Standard or Full, hit start, and follow along with the timer. That's it.

Do today's session: https://romrx.io/app

We're glad you're here.
The ROMRx team

${FOOT}`;
const tokLinks = { unsubUrl: "https://romrx.io/app/unsubscribe?t={token}", oneClick: "x" };
Deno.test("copy: C1 and C2 render Grant rewrites v1 word for word with the shared POSTAL_LINE", () => {
  const c1 = buildCatchupEmail({ kind: "retest_overdue", first_name: "Alex" }, tokLinks, POSTAL_LINE);
  assertEquals([c1.subject, c1.preview, c1.text], ["Your 6-week retest is due", "Time to see how far you've come.", EXPECT_C1]);
  const c2 = buildCatchupEmail({ kind: "long_lapsed", first_name: "Alex" }, tokLinks, POSTAL_LINE);
  assertEquals([c2.subject, c2.preview, c2.text], ["Your ROMRx session is ready when you are", "Quick, Standard or Full. You pick.", EXPECT_C2]);
});
Deno.test("copy: C2 says 'hit start' (live player button label is Start, Jim 3:52 PM ET) in text and HTML, never 'hit play'", () => {
  const c2 = buildCatchupEmail({ kind: "long_lapsed", first_name: "Alex" }, tokLinks, POSTAL_LINE);
  for (const part of [c2.text, c2.html]) {
    assert(part.includes("Pick Quick, Standard or Full, hit start, and follow along with the timer."));
    assertFalse(/hit play/i.test(part));
  }
});
Deno.test("copy: both catch-ups: no settings line in the body, no 'coach', no em dash, no price, no aging words; footer has unsubscribe + postal", () => {
  for (const k of CATCHUP_KINDS) {
    const t = buildCatchupEmail({ kind: k, first_name: "Alex" }, { unsubUrl: "u", oneClick: "x" }, POSTAL_LINE);
    const all = `${t.subject} ${t.preview} ${t.text} ${t.html}`;
    for (const bad of [/coach/i, /\u2014/, /\$\d/, /\b(aging|ageing|older|younger|age)\b/i, /Want fewer emails|change your reminder time/i]) assertFalse(bad.test(all), `${k} ${bad}`);
    assert(t.html.includes(POSTAL_LINE) && t.text.endsWith(POSTAL_LINE));
    assert(t.html.includes(FOOT_HTML("u")), "one link on the whole phrase, then the postal line");
    assertFalse(/romrx\.io\/legal|Manage reminders|getting this because/.test(t.text + t.html));
    assertEquals(t.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
  }
  assertEquals(Object.keys(CATCHUP_COPY), [...CATCHUP_KINDS]);
});

// ---------- v15 live retest wording (Grant 2026-11-30 3:26 PM ET), every brand ----------
import { BRANDS, buildEmail } from "../source/email.ts";
Deno.test("v15 retest: approved body and preview; one footer link (own retest token) + postal line, for base, bjj and bodybuilding", () => {
  for (const key of ["base", "bjj", "bodybuilding"]) {
    const d = { kind: "retest" as Kind, user_id: U, email: "user@example.com", first_name: "Alex", active_sport: key === "base" ? "general" : key, email_id: "x", local_date: "2026-12-01" };
    const e = buildEmail(d, BRANDS[key], { offKind: "K", offAll: "A", oneClick: "O" }, POSTAL_LINE);
    assert(e.html.includes(">Your 6-week retest is ready when you are.</div>"), key);
    assertEquals(e.subject, "Time for your ROMRx retest");
    const site = BRANDS[key].appBase;
    assertEquals(e.text, `Hi Alex,\n\nIt has been about six weeks since your last ROMRx assessment. Your retest is ready whenever you are.\n\nStart my retest: ${site}/onboarding/assessment\n\nUnsubscribe or adjust email settings here (K)\n${POSTAL_LINE}`, key);
    assert(e.html.includes(FOOT_HTML("K")), key);
    assertFalse(/getting this because|Turn off|t=A|A"|mailto/.test(e.html + e.text), key);
    assertEquals(e.headers["List-Unsubscribe"], "<O>");
  }
});

// ---------- shared contract (7ee710c): bundled copies match the canonical _shared files; column name ----------
import { UPDATES_OPT_OUT_COLUMN, UPDATES_OPT_OUT_TABLE, UPDATES_SCOPE } from "../_shared/updates_optout.ts";
Deno.test("shared contract: lifecycle-emails bundles byte-identical unsub_token.ts and updates_optout.ts; users.updates_opt_out, scope updates", async () => {
  for (const f of ["unsub_token.ts", "updates_optout.ts"]) {
    assertEquals(await Deno.readTextFile(new URL(`../_shared/${f}`, import.meta.url)), await Deno.readTextFile(new URL(`../../_shared/${f}`, import.meta.url)), f);
  }
  assertEquals([UPDATES_OPT_OUT_TABLE, UPDATES_OPT_OUT_COLUMN, UPDATES_SCOPE], ["users", "updates_opt_out", "updates"]);
  const idx = await Deno.readTextFile(new URL("../source/index.ts", import.meta.url));
  assert(idx.includes("sb.from(UPDATES_OPT_OUT_TABLE).select(UPDATES_OPT_OUT_COLUMN)"));
});

// ---------- v15 lapsed (Grant rewrites v1 EMAIL 2), every brand; footer links map to the lapsed and all tokens ----------
const EXPECT_LAPSED = (site: string, unsub: string) => `Hi Alex,

Good news: your plan saved your spot. Today's session is ready and waiting, and today is a great day to jump back in.

Open today's session: ${site}/dashboard/my-protocol

We're cheering you on.
The ROMRx team

Unsubscribe or adjust email settings here (${unsub}?t={lapsed-token})
ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774`;
Deno.test("v15 lapsed: word for word for base; bjj and bodybuilding use their own site links; preview and subject", () => {
  const sites: Record<string, [string, string]> = {
    base: ["https://romrx.io/app", "https://romrx.io/app/unsubscribe"], bjj: ["https://romrxbjj.com", "https://romrxbjj.com/unsubscribe"],
    bodybuilding: ["https://romrxbodybuilding.com", "https://romrxbodybuilding.com/unsubscribe"],
  };
  for (const [key, [site, unsub]] of Object.entries(sites)) {
    const d = { kind: "lapsed" as Kind, user_id: U, email: "user@example.com", first_name: "Alex", active_sport: key === "base" ? "general" : key, email_id: "x", local_date: "2026-12-01", next_check_line: "Your retest is ready now." };
    const e = buildEmail(d, BRANDS[key], { offKind: `${unsub}?t={lapsed-token}`, offAll: `${unsub}?t={all-token}`, oneClick: "O" }, POSTAL_LINE);
    assertEquals(e.subject, "Your ROMRx plan is still here");
    assert(e.html.includes(">Your spot is saved. Jump back in today.</div>"), key);
    assertEquals(e.text, EXPECT_LAPSED(site, unsub), key);
    assertFalse(/Want fewer emails|Settings|sent to|Your retest is ready now/.test(e.text), `${key}: no settings, sent-to or next-check line`);
    assert(e.html.includes(POSTAL_LINE));
  }
});
Deno.test("v15 lapsed through the handler: the one footer link = lapsed-scope token, header = lapsed one-click", async () => {
  const c = cand({ latest_assessment: { id: "a1", assessed_at: "2026-11-01T15:00:00Z" }, last_sign_in_at: null, last_app_event_at: "2026-11-17T12:00:00Z", session_dates: [] });
  const x = deps(MASTER, [c]);
  const b = await post(x.d, "?kind=lapsed");
  assertEquals(b.results.lapsed.sent, 1);
  const s = x.log.sends[0];
  const m = /Unsubscribe or adjust email settings here \(https:\/\/romrx\.io\/app\/unsubscribe\?t=([^)]+)\)/.exec(s.text)!;
  assertEquals(await verifyUnsubToken(SECRET, decodeURIComponent(m[1])), { userId: U, scope: "lapsed" });
  assertEquals((s.html.match(/<a href=/g) ?? []).length, 2, "button + one footer link");
  const head = decodeURIComponent(/\?t=([^&>]+)/.exec(s.headers["List-Unsubscribe"])![1]);
  assertEquals((await verifyUnsubToken(SECRET, head))?.scope, "lapsed");
});
