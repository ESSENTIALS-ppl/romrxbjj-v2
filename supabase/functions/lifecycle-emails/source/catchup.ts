// B: one-time catch-up emails (Jim 2026-11-30 3:09 PM ET: "Yes to a and b but I need to see the email drafts before any go out").
// BUILD ONLY, not deployed. Each kind has its own send switch, OFF unless exactly "on":
//   RETEST_OVERDUE_SEND (C1, kind retest_overdue)   LONG_LAPSED_SEND (C2, kind long_lapsed)
// Both also need the function's master switch LIFECYCLE_EMAILS_SEND. Words: Kai v4 (kai-catchup-emails-v4.md, sha256 b2a16b00...), word for word.
// Rules (pure, no I/O):
//  - C1 retest_overdue: last FULL assessment is 49 or more days old (the live retest owns days 42-48), and the user never had
//    lc-retest-<that assessment id> and never had any retest_overdue email. Gate = the live retest opt-in (Check reminders on
//    + retest_opt_in_at or the A backfill marker retest_backfill_at).
//  - C2 long_lapsed: quiet for 18 or more local days (more than 17), quiet measured exactly as the live lapsed email
//    (latest of sessions, full assessment, sign-in, web app event; fail closed if the activity read failed). Needs a plan and an
//    assessment. Skipped if a live lapsed email was sent on or after the first day of this quiet stretch, and if any long_lapsed was ever sent.
//    Gate = the live lapsed opt-in (Plan day reminders on + protocol_opt_in_at or lapsed_backfill_at).
//  - Both: Base active only (copy talks about the Base plan; sent from ROMRx <hello@romrx.io> with romrx.io links for every sport),
//    once per person ever (email_sends ids "lc-retestoverdue" / "lc-longlapsed", primary key (user_id, email_id) blocks a repeat),
//    at the user's reminder time (same 3-hour window as live), and the live skips (audience, toggle, opt-in, marketing_opt_out,
//    pending deletion, no email) plus: test accounts, users.updates_opt_out (fail closed if unread), send-history unread.
//  - Win-back cap (Grant, Nov 28): at most 2 emails per person in any 30 days across CAP_PREFIXES (these two kinds and any
//    win-back kind). Service reminders (protocol, retest, lapsed, check7/14, digest, rombot check-in) are not counted.
//  - Spacing (proposal, change CATCHUP_GAP_DAYS if Grant/Jim want): no capped email within 7 days of another capped email,
//    and at most one catch-up per person per run. C1 goes first when both are due.
import {
  type Candidate, explicitOn, firstName, inSendWindow, type Kind, LAPSED_DAYS, LAPSED_GRACE_DAYS, lastActivityLocalDate, localParts,
  reminderHour, RETEST_DAYS, RETEST_GRACE_DAYS, ymdAdd,
} from "./logic.ts";
import { BASE_CONFIRM_PAGE, updatesBlocked } from "../_shared/updates_optout.ts";

export type CatchupKind = "retest_overdue" | "long_lapsed";
export const CATCHUP_KINDS: readonly CatchupKind[] = ["retest_overdue", "long_lapsed"]; // order = priority
export const CATCHUP_SWITCH: Readonly<Record<CatchupKind, string>> = { retest_overdue: "RETEST_OVERDUE_SEND", long_lapsed: "LONG_LAPSED_SEND" };
export const CATCHUP_EMAIL_ID: Readonly<Record<CatchupKind, string>> = { retest_overdue: "lc-retestoverdue", long_lapsed: "lc-longlapsed" };
/** Which live opt-in each catch-up rides on (same toggle and marker rules as the live email). */
export const CATCHUP_GATE: Readonly<Record<CatchupKind, Kind>> = { retest_overdue: "retest", long_lapsed: "lapsed" };
/** C1 starts the day after the live retest window ends: 42 + 7 = day 49 after the last full assessment. */
export const RETEST_OVERDUE_DAYS = RETEST_DAYS + RETEST_GRACE_DAYS; // 49
/** C2 starts the day after the live lapsed window ends: 14 + 3 = day 17 is the last lapsed day, so day 18. */
export const LONG_LAPSED_DAYS = LAPSED_DAYS + LAPSED_GRACE_DAYS + 1; // 18
export const CAP_WINDOW_DAYS = 30;
export const CAP_MAX = 2;
export const CATCHUP_GAP_DAYS = 7;
/** email_sends ids that count toward the 2-per-30-days cap. "winback" reserves any future win-back kind (none exists today). */
export const CAP_PREFIXES: readonly string[] = ["lc-retestoverdue", "lc-longlapsed", "winback", "lc-winback"];
export const TEST_ID_PREFIXES: readonly string[] = ["7c71e421", "076ce453", "ebfe4f3d"];

export function catchupOn(v: string | null | undefined): boolean { return v === "on"; }

export interface SendRow { email_id: string; sent_at: string; }
/** Extra per-user facts the catch-ups need (loader in index.ts). Missing = fail closed. */
export interface CatchupFacts {
  base_status?: string | null;
  is_test?: boolean | null;          // public.is_test_account(email); null/undefined = unknown = skip
  updates_opt_out?: boolean | null;  // users.updates_opt_out (shared migration 20261130_updates_opt_out); null/undefined = unread = skip
  history?: SendRow[] | null;        // this user's email_sends rows that matter (catch-up, win-back, lc-retest-*, lc-lapsed-*); null = unread = skip
}
export type CatchupCandidate = Candidate & CatchupFacts;

export type CatchupSkip =
  | "not_canary" | "no_pref" | "toggle_off" | "not_explicit" | "marketing_opt_out" | "deletion_requested" | "no_email"
  | "test_account" | "updates_opt_out" | "updates_unknown" | "history_unknown" | "not_base_active" | "outside_send_window"
  | "no_assessment" | "no_protocol" | "not_due" | "already_sent" | "live_already_sent" | "cap_reached" | "too_soon" | "one_per_run"
  | "activity_unknown";

export interface CatchupDue {
  kind: CatchupKind; user_id: string; email: string; first_name: string; email_id: string; local_date: string; send_hour_local: number;
}

const DAY = 86400000;
export function capCount(history: SendRow[], now: Date): number {
  const from = now.getTime() - CAP_WINDOW_DAYS * DAY;
  return history.filter((r) => CAP_PREFIXES.some((p) => r.email_id === p || r.email_id.startsWith(p + "-")) && Date.parse(r.sent_at) > from).length;
}
export function lastCapped(history: SendRow[]): number | null {
  const ts = history.filter((r) => CAP_PREFIXES.some((p) => r.email_id === p || r.email_id.startsWith(p + "-"))).map((r) => Date.parse(r.sent_at)).filter(Number.isFinite);
  return ts.length ? Math.max(...ts) : null;
}
/** Local date of the latest activity, same inputs and order as the live lapsedDueOn. null = no activity at all. */
export function quietSince(c: Candidate, tz: string | null | undefined): string | null {
  const lastSess = lastActivityLocalDate(c, tz);
  if (!lastSess) return null;
  let last = lastSess;
  for (const at of [c.last_sign_in_at, c.last_app_event_at, c.last_session_at]) {
    if (!at) continue;
    const t = Date.parse(at);
    if (Number.isFinite(t)) { const d = localParts(new Date(t), tz).date; if (d > last) last = d; }
  }
  return last;
}

export function planCatchups(now: Date, cands: CatchupCandidate[], opts: { all: boolean; canary: ReadonlySet<string>; kinds?: readonly CatchupKind[] }) {
  const kinds = opts.kinds ?? CATCHUP_KINDS;
  const due: CatchupDue[] = [];
  const skipped: Record<CatchupKind, Partial<Record<CatchupSkip, number>>> = { retest_overdue: {}, long_lapsed: {} };
  for (const c of cands) {
    let picked = false;
    for (const kind of CATCHUP_KINDS) {
      if (!kinds.includes(kind)) continue;
      const skip = (r: CatchupSkip) => { skipped[kind][r] = (skipped[kind][r] ?? 0) + 1; };
      const gate = CATCHUP_GATE[kind];
      if (!opts.all && !opts.canary.has(c.user_id)) { skip("not_canary"); continue; }
      if (!c.pref) { skip("no_pref"); continue; }
      const field = gate === "retest" ? c.pref.retest_reminders : c.pref.email_reminders;
      if (field !== true) { skip("toggle_off"); continue; }
      if (!explicitOn(c.pref, gate)) { skip("not_explicit"); continue; }
      if (c.marketing_opt_out === true) { skip("marketing_opt_out"); continue; }
      if (c.deletion_requested) { skip("deletion_requested"); continue; }
      if (!c.email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(c.email)) { skip("no_email"); continue; }
      if (c.is_test !== false || TEST_ID_PREFIXES.some((p) => c.user_id.toLowerCase().startsWith(p))) { skip("test_account"); continue; }
      if (updatesBlocked({ updates_opt_out: c.updates_opt_out })) { skip("updates_opt_out"); continue; } // shared rule (marketing checked above)
      if (c.updates_opt_out !== false) { skip("updates_unknown"); continue; }
      if (!Array.isArray(c.history)) { skip("history_unknown"); continue; }
      if (c.base_status !== "active") { skip("not_base_active"); continue; }
      const lp = localParts(now, c.pref.timezone);
      const hour = reminderHour(c.pref.reminder_time);
      if (!inSendWindow(lp.hour, hour)) { skip("outside_send_window"); continue; }
      const h = c.history;
      if (h.some((r) => r.email_id === CATCHUP_EMAIL_ID[kind])) { skip("already_sent"); continue; }
      if (kind === "retest_overdue") {
        if (!c.latest_assessment) { skip("no_assessment"); continue; }
        const at = Date.parse(c.latest_assessment.assessed_at);
        if (!Number.isFinite(at) || (now.getTime() - at) / DAY < RETEST_OVERDUE_DAYS) { skip("not_due"); continue; }
        if (h.some((r) => r.email_id === `lc-retest-${c.latest_assessment!.id}`)) { skip("live_already_sent"); continue; }
      } else {
        if (!c.has_protocol) { skip("no_protocol"); continue; }
        if (!c.latest_assessment && !c.schedule?.last_assessed_at) { skip("no_assessment"); continue; }
        if (c.activity_read_failed) { skip("activity_unknown"); continue; }
        const last = quietSince(c, c.pref.timezone);
        if (!last || lp.date < ymdAdd(last, LONG_LAPSED_DAYS)) { skip("not_due"); continue; }
        // The live lapsed id uses a different date (sessions/assessment only), so match on WHEN it was sent: any live lapsed
        // email sent on or after the first quiet day means this stretch already got its lapsed email.
        if (h.some((r) => r.email_id.startsWith("lc-lapsed-") && Number.isFinite(Date.parse(r.sent_at)) && localParts(new Date(Date.parse(r.sent_at)), c.pref!.timezone).date >= last)) {
          skip("live_already_sent"); continue;
        }
      }
      if (capCount(h, now) >= CAP_MAX) { skip("cap_reached"); continue; }
      const lc = lastCapped(h);
      if (lc !== null && now.getTime() - lc < CATCHUP_GAP_DAYS * DAY) { skip("too_soon"); continue; }
      if (picked) { skip("one_per_run"); continue; }
      picked = true;
      due.push({ kind, user_id: c.user_id, email: c.email, first_name: firstName(c.full_name, c.email), email_id: CATCHUP_EMAIL_ID[kind], local_date: lp.date, send_hour_local: hour });
    }
  }
  return { due, skipped };
}

// ---- Copy: Kai v4 word for word (/workspace/research/auto-emails/kai-catchup-emails-v4.md, sha256 b2a16b008b836dab43b3bb40cbb550e04b0f991fed15c48b096c3245a9bbc78f).
// NOT SENT. Jim must see all four reminder emails before any goes out.
export const CATCHUP_FROM = { from: "ROMRx <hello@romrx.io>", replyTo: "hello@romrx.io" } as const;
export const CATCHUP_SETTINGS_URL = "https://romrx.io/app/dashboard/settings";
export const CATCHUP_CONFIRM_PAGE = BASE_CONFIRM_PAGE; // shared contract: https://romrx.io/app/unsubscribe
export const CATCHUP_COPY: Readonly<Record<CatchupKind, { subject: string; preview: string; body: readonly string[] }>> = {
  retest_overdue: {
    subject: "Your 6-week retest is due",
    preview: "A retest keeps your plan and My Body current.",
    body: [
      "Your last full ROMRx assessment was more than 6 weeks ago, so your retest is due. Retests are every 6 weeks.",
      "A retest now keeps your plan and My Body current, so you can see what changed in each area next to where you started.",
      "No need to finish in one go. The assessment saves as you go, and you can finish on any device within 48 hours.",
      "Start your retest: https://romrx.io/app",
      "You can change your reminder time in Settings: https://romrx.io/app/dashboard/settings",
      "The ROMRx team",
    ],
  },
  long_lapsed: {
    subject: "Your ROMRx session is ready when you are",
    preview: "Pick Quick, Standard or Full and jump back in.",
    body: [
      "Your ROMRx plan is still there, right where you left it.",
      "The easiest way back is today's session. Pick Quick, Standard or Full, whatever fits your day, and the follow-along player walks you through it with a timer.",
      "Do today's session: https://romrx.io/app",
      "You can change your reminder time in Settings: https://romrx.io/app/dashboard/settings",
      "The ROMRx team",
    ],
  },
};
export const CATCHUP_WHY = "You're getting this because reminders are on in your ROMRx settings.";
export const CATCHUP_UNSUB_LABEL = "Unsubscribe from update emails";
export const CATCHUP_MANAGE_LABEL = "Manage reminders in Settings";
export const CATCHUP_LEGAL = "romrx.io/legal";

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const linkify = (s: string) => esc(s).replace(/https:\/\/[^\s<]+/g, (u) => `<a href="${u}" style="color:#008080;">${u}</a>`);

/** Builds one catch-up email. unsubUrl = confirm page with the signed "updates" token; oneClick = the unsubscribe POST endpoint with it. */
export function buildCatchupEmail(d: Pick<CatchupDue, "kind" | "first_name">, links: { unsubUrl: string; oneClick: string }, postalLine: string) {
  const c = CATCHUP_COPY[d.kind];
  const hello = `Hi ${d.first_name},`;
  const footer = [CATCHUP_WHY, `${CATCHUP_UNSUB_LABEL}: ${links.unsubUrl}`, `${CATCHUP_MANAGE_LABEL}: ${CATCHUP_SETTINGS_URL}`, CATCHUP_LEGAL, postalLine];
  const text = [hello, "", ...c.body.flatMap((l, i) => i === 0 ? [l] : ["", l]), "", "---", ...footer].join("\n");
  const P = (s: string) => `    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${s}</p>`;
  const F = (s: string) => `<p style="font-size:11px;color:#5a7070;text-align:center;margin:4px 0;">${s}</p>`;
  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f8fcfc;font-family:Inter,system-ui,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;">${esc(c.preview)}</div>
<div style="max-width:600px;margin:0 auto;padding:32px 24px;">
  <div style="margin-bottom:24px;"><span style="font-family:Georgia,serif;font-size:22px;font-weight:700;color:#1a2e2e;">ROMRx</span></div>
  <div style="background:#fff;border-radius:12px;border:1px solid #cde0e0;padding:32px;">
${[P(esc(hello)), ...c.body.map((l) => P(linkify(l)))].join("\n")}
  </div>
  <div style="margin-top:20px;">
  ${F(esc(CATCHUP_WHY))}
  ${F(`<a href="${esc(links.unsubUrl)}" style="color:#008080;">${esc(CATCHUP_UNSUB_LABEL)}</a>`)}
  ${F(`<a href="${CATCHUP_SETTINGS_URL}" style="color:#008080;">${esc(CATCHUP_MANAGE_LABEL)}</a>`)}
  ${F(`<a href="https://romrx.io/legal" style="color:#008080;">${CATCHUP_LEGAL}</a>`)}
  ${F(esc(postalLine))}
  </div>
</div></body></html>`;
  return {
    subject: c.subject, preview: c.preview, html, text,
    headers: { "List-Unsubscribe": `<${links.oneClick}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" },
  };
}
