// features-update-email tests (Nov 30 2026). No network: every dependency is a fake.
import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { type Deps, EMAIL_ID, handle, EXCLUDED_USER_IDS, MAX_RECIPIENTS, type Recipient, SEND_CONFIRM, UNSUB_SCOPE, VARIANTS_OFF } from "../source/handler.ts";
import { COPY_READY } from "../source/email.ts";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { verifyUnsubToken } from "../_shared/unsub_token.ts";

const SECRET = "s".repeat(40);
const id = (n: number) => `${String(n).padStart(8, "a")}-1111-4111-8111-111111111111`;
const rec = (n: number, over: Partial<Recipient> = {}): Recipient => ({ user_id: id(n), email: "user@example.com", full_name: `Alex${n} Rider`, marketing_opt_out: false, updates_opt_out: false, variant: "U1", ...over });

function deps(list: Recipient[], over: Partial<Deps> = {}, env: Record<string, string> = { FEATURES_UPDATE_SEND: "on", UNSUBSCRIBE_HMAC_SECRET: SECRET }) {
  const sent: Array<Record<string, unknown>> = [];
  const claims = new Set<string>();
  const log: string[] = [];
  const d: Deps = {
    env: (k) => env[k], cronOk: () => Promise.resolve(true), load: () => Promise.resolve(list),
    isTest: (e) => Promise.resolve(e === "hello@romrx.io"), deletionRequested: (u) => Promise.resolve(u === id(99)),
    claim: (u, e) => { const k = `${u}:${e}`; if (claims.has(k)) return Promise.resolve(false); claims.add(k); log.push(`claim:${k}`); return Promise.resolve(true); },
    release: (u, e) => { claims.delete(`${u}:${e}`); log.push(`release:${u}`); return Promise.resolve(); },
    send: (p) => { sent.push(p); return Promise.resolve(true); }, sleep: () => Promise.resolve(), copyReadyForTest: true, ...over,
  };
  return { d, sent, claims, log };
}
const post = (body: unknown, q = "") => new Request(`https://x.test/features-update-email${q}`, { method: "POST", body: body === undefined ? undefined : JSON.stringify(body) });

Deno.test("copy ready: Grant v3 passed Vera (EVIDENCE-v6); the send still needs FEATURES_UPDATE_SEND=on and the send body", () => { assertEquals(COPY_READY, true); });

Deno.test("forbidden without the cron secret; GET not allowed", async () => {
  const { d } = deps([rec(1)], { cronOk: () => Promise.resolve(false) });
  assertEquals((await handle(post({ send: SEND_CONFIRM }), d)).status, 403);
  const g = deps([rec(1)]);
  assertEquals((await handle(new Request("https://x.test/f", { method: "GET" }), g.d)).status, 405);
});

Deno.test("default is dry run: empty body sends nothing and reports counts only (no addresses)", async () => {
  const { d, sent, log } = deps([rec(1), rec(2)]);
  const r = await (await handle(post(undefined), d)).json();
  assertEquals(r.dry_run, true); assertEquals(r.eligible, 2); assertEquals(r.blockers, ["no_send_body"]);
  assertEquals(sent.length, 0); assertEquals(log.length, 0);
  assert(!JSON.stringify(r).includes("@"));
});

Deno.test("each gate alone blocks the send", async () => {
  const cases: Array<[string, Request, Partial<Deps>, Record<string, string>]> = [
    ["send_flag_off", post({ send: SEND_CONFIRM }), {}, { UNSUBSCRIBE_HMAC_SECRET: SECRET }],
    ["send_flag_off", post({ send: SEND_CONFIRM }), {}, { FEATURES_UPDATE_SEND: "ON", UNSUBSCRIBE_HMAC_SECRET: SECRET }],
    ["no_send_body", post({ send: "yes" }), {}, { FEATURES_UPDATE_SEND: "on", UNSUBSCRIBE_HMAC_SECRET: SECRET }],
    ["dry_run_param", post({ send: SEND_CONFIRM }, "?dry_run=1"), {}, { FEATURES_UPDATE_SEND: "on", UNSUBSCRIBE_HMAC_SECRET: SECRET }],
    ["copy_not_ready", post({ send: SEND_CONFIRM }), { copyReadyForTest: false }, { FEATURES_UPDATE_SEND: "on", UNSUBSCRIBE_HMAC_SECRET: SECRET }],
    ["no_signing_secret", post({ send: SEND_CONFIRM }), {}, { FEATURES_UPDATE_SEND: "on" }],
  ];
  for (const [want, req, over, env] of cases) {
    const { d, sent } = deps([rec(1)], over, env);
    const r = await (await handle(req, d)).json();
    assertEquals(r.dry_run, true, want); assertEquals(r.blockers, [want], want); assertEquals(sent.length, 0, want);
  }
});

Deno.test("refuses to send above MAX_RECIPIENTS", async () => {
  const many = Array.from({ length: MAX_RECIPIENTS + 1 }, (_, i) => rec(1000 + i));
  const { d, sent } = deps(many);
  const r = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(r.blockers, ["over_max_recipients"]); assertEquals(sent.length, 0);
});

Deno.test("skips no-email, marketing opt-out, updates opt-out, known test ids, is_test_account, pending deletion", async () => {
  const list = [
    rec(1), rec(2, { email: null }), rec(3, { email: "  " }), rec(4, { marketing_opt_out: true }), rec(5, { updates_opt_out: true }),
    { ...rec(6), user_id: "7c71e421-0000-4000-8000-000000000000" }, { ...rec(7), user_id: "076ce453-0000-4000-8000-000000000000" },
    { ...rec(8), user_id: "ebfe4f3d-0619-4460-a5f7-08217ea31909" }, rec(9, { email: "hello@romrx.io" }), rec(99),
  ];
  const { d, sent } = deps(list);
  const r = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(r.eligible, 1);
  assertEquals(r.skipped, { no_email: 2, marketing_opt_out: 1, updates_opt_out: 1, test_account: 4, deletion_requested: 1 });
  assertEquals(r.results, { sent: 1, already: 0, failed: 0 });
  assertEquals(sent.length, 1); assertEquals(sent[0].to, "user@example.com");
});

Deno.test("send: signed updates token in footer link and one-click header, postal footer, ROMRx sender", async () => {
  const { d, sent } = deps([rec(1)]);
  await handle(post({ send: SEND_CONFIRM }), d);
  const p = sent[0] as { from: string; replyTo: string; html: string; text: string; headers: Record<string, string> };
  assertEquals(p.from, "ROMRx <hello@romrx.io>"); assertEquals(p.replyTo, "hello@romrx.io");
  assertEquals(p.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
  const m = p.headers["List-Unsubscribe"].match(/^<https:\/\/cqzvqzwwevnflinxgnpp\.supabase\.co\/functions\/v1\/unsubscribe\?t=([^&>]+)&b=base>$/);
  assert(m, p.headers["List-Unsubscribe"]);
  assertEquals(await verifyUnsubToken(SECRET, m![1]), { userId: id(1), scope: UNSUB_SCOPE });
  assertEquals(UNSUB_SCOPE, "updates");
  assertStringIncludes(p.html, `https://romrx.io/app/unsubscribe?t=${m![1]}`);
  assertStringIncludes(p.text, `https://romrx.io/app/unsubscribe?t=${m![1]}`);
  assertStringIncludes(p.html, POSTAL_LINE); assertStringIncludes(p.text, POSTAL_LINE);
  assertEquals(POSTAL_LINE, "ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774");
  assert(!p.html.includes("user@example.com"), "address not printed in the body");
  assert(!/[\u2013\u2014]/.test(p.html + p.text), "no em or en dashes");
  assert(!/coach/i.test(p.html + p.text), "no coach wording");
});

Deno.test("dedupe: one per user via email_sends claim; a re-run sends nothing", async () => {
  const { d, sent, log } = deps([rec(1), rec(2)]);
  const a = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  const b = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(a.results, { sent: 2, already: 0, failed: 0 });
  assertEquals(b.results, { sent: 0, already: 2, failed: 0 });
  assertEquals(sent.length, 2);
  assert(log.every((l) => !l.startsWith("claim:") || l.endsWith(`:${EMAIL_ID}`)));
});

Deno.test("failed send releases the claim so a re-run can retry; claim error counts as failed and sends nothing", async () => {
  const f = deps([rec(1)], { send: () => Promise.resolve(false) });
  const r = await (await handle(post({ send: SEND_CONFIRM }), f.d)).json();
  assertEquals(r.results, { sent: 0, already: 0, failed: 1 }); assertEquals(f.claims.size, 0); assert(f.log.includes(`release:${id(1)}`));
  const c = deps([rec(1)], { claim: () => Promise.reject(new Error("x")) });
  const r2 = await (await handle(post({ send: SEND_CONFIRM }), c.d)).json();
  assertEquals(r2.results, { sent: 0, already: 0, failed: 1 }); assertEquals(c.sent.length, 0);
});

Deno.test("first name: from full_name, else 'there' (never the address)", async () => {
  const { d, sent } = deps([rec(1, { full_name: null })]);
  await handle(post({ send: SEND_CONFIRM }), d);
  assertStringIncludes((sent[0] as { text: string }).text, "Hi there,");
});

Deno.test("Grant 4:19 PM ET: the unflagged smoke-test account is skipped by full id (and only that id)", async () => {
  assertEquals([...EXCLUDED_USER_IDS][0], "e60cdb1c-c0e2-4e0d-809e-adcafe6facfd");
  const smoke = { ...rec(1), user_id: "e60cdb1c-c0e2-4e0d-809e-adcafe6facfd" };
  const upper = { ...rec(2), user_id: "E60CDB1C-C0E2-4E0D-809E-ADCAFE6FACFD" };
  const near = { ...rec(3), user_id: "e60cdb1c-0000-4000-8000-000000000000" };
  const { d, sent } = deps([smoke, upper, near]);
  const r = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(r.skipped, { test_account: 2 });
  assertEquals(r.results, { sent: 1, already: 0, failed: 0 });
  assertEquals(sent.length, 1);
});

Deno.test("Jim 5:07 PM ET: the four Sep 21 bulk-import rows are skipped by full id; same-prefix ids still send", async () => {
  const BULK = ["48a9640d-bb65-4043-9001-291c5bcf728f", "d637d856-98ec-428a-a167-08bcdabfcf48", "79c4cf6a-d09e-4803-8c8f-694859f8e27d", "569ac141-cd8a-4bb8-a422-5aa148439928"];
  assertEquals([...EXCLUDED_USER_IDS], ["e60cdb1c-c0e2-4e0d-809e-adcafe6facfd", ...BULK]);
  const list = [...BULK.map((id, i) => ({ ...rec(10 + i), user_id: id })), ...BULK.map((id, i) => ({ ...rec(20 + i), user_id: `${id.slice(0, 8)}-0000-4000-8000-000000000000` }))];
  const { d, sent } = deps(list);
  const r = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(r.skipped, { test_account: 4 });
  assertEquals(r.results, { sent: 4, already: 0, failed: 0 });
  assertEquals(sent.length, 4);
});

Deno.test("Jim 5:08 PM ET: U3 is off. A U3 recipient is never sent (screen guard), whatever the id; U1/U2 still send", async () => {
  assertEquals([...VARIANTS_OFF], ["U3"]);
  const list = [{ ...rec(1), variant: "U3" }, { ...rec(2), variant: "U3" }, { ...rec(3), variant: "U1" }, { ...rec(4), variant: "U2" }];
  const { d, sent } = deps(list);
  const dry = await (await handle(post({}), d)).json();
  assertEquals(dry.by_variant, { U1: 1, U2: 1 }); assertEquals(dry.skipped, { variant_off: 2 });
  const r = await (await handle(post({ send: SEND_CONFIRM }), d)).json();
  assertEquals(r.results, { sent: 2, already: 0, failed: 0 });
  assertEquals(sent.length, 2);
  for (const s of sent as Array<{ text: string }>) assert(!s.text.includes("Your free assessment gave you your results."));
});
