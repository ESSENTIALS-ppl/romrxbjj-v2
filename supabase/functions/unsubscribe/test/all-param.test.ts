// Confirm page second button (Grant, Nov 30 2026 3:51 PM ET, BUILD ONLY): any valid signed link can also ask for "all".
// Default = the link's own scope. The List-Unsubscribe header URL (no all=1) stays scoped. No network.
import { assertEquals } from "jsr:@std/assert@1";
import { SCOPES, signUnsubToken, type UnsubScope } from "../_shared/unsub_token.ts";
import { ALL_PARAM, ALL_VALUE, handleTokenRequest, ONE_CLICK_BODY } from "../source/token_path.ts";
import { applyOptOut } from "../source/apply.ts";

const U = "33333333-3333-4333-8333-333333333333";
const SECRET = "a".repeat(40);
const BASE = "https://x.supabase.co/functions/v1/unsubscribe";
const post = (q: string, body = ONE_CLICK_BODY) => new Request(`${BASE}?${q}`, { method: "POST", body });
function deps() {
  const calls: string[] = [];
  return { calls, d: { secret: SECRET, apply: (u: string, s: UnsubScope) => { calls.push(`apply:${u}:${s}`); return Promise.resolve(1); }, log: (u: string, s: UnsubScope, l: UnsubScope) => { calls.push(`log:${u}:${s}:${l}`); return Promise.resolve(); } } };
}
// Records the real writes applyOptOut makes for a scope (same fake as updates-scope.test.ts).
async function writes(scope: UnsubScope) {
  const calls: unknown[] = [];
  const a = { from: (table: string) => ({ update: (values: Record<string, unknown>) => ({ eq: (col: string, val: string) => ({ select: () => { calls.push({ table, values, col, val }); return Promise.resolve({ data: [{ id: "r" }], error: null }); } }) }) }) };
  await applyOptOut(a, U, scope);
  return calls;
}
const ALL_WRITES = [
  { table: "users", values: { marketing_opt_out: true }, col: "id", val: U },
  { table: "notification_preferences", values: { retest_reminders: false, email_reminders: false, weekly_digest: false }, col: "user_id", val: U },
];

Deno.test("all=1 constants", () => { assertEquals([ALL_PARAM, ALL_VALUE], ["all", "1"]); });

for (const scope of SCOPES) {
  Deno.test(`${scope} link: no all = its own scope (unchanged); all=1 = "all" writes; header URL stays scoped`, async () => {
    const t = encodeURIComponent((await signUnsubToken(SECRET, U, scope))!);
    const own = deps();
    assertEquals(await handleTokenRequest(post(`t=${t}`), own.d), { status: 200, body: { ok: true } });
    assertEquals(own.calls, [`apply:${U}:${scope}`, `log:${U}:${scope}:${scope}`]);
    const hdr = deps(); // exactly the List-Unsubscribe header URL the senders put in mail
    assertEquals(await handleTokenRequest(post(`t=${t}&b=base`), hdr.d), { status: 200, body: { ok: true } });
    assertEquals(hdr.calls, [`apply:${U}:${scope}`, `log:${U}:${scope}:${scope}`]);
    const all = deps();
    assertEquals(await handleTokenRequest(post(`t=${t}&all=1`), all.d), { status: 200, body: { ok: true } });
    assertEquals(all.calls, [`apply:${U}:all`, `log:${U}:all:${scope}`]);
    const bad = deps();
    assertEquals((await handleTokenRequest(post(`t=${t}&all=yes`), bad.d))!.status, 400);
    assertEquals(bad.calls, []);
    const get = deps();
    const g = await handleTokenRequest(new Request(`${BASE}?t=${t}&all=1`, { method: "GET" }), get.d);
    assertEquals(g!.status, 302); assertEquals(get.calls, []);
    const nobody = deps();
    assertEquals((await handleTokenRequest(post(`t=${t}&all=1`, ""), nobody.d))!.status, 400);
    assertEquals(nobody.calls, []);
  });
}

Deno.test("all=1 with a forged or wrong-secret token applies nothing (400 invalid_token)", async () => {
  const t = encodeURIComponent((await signUnsubToken("z".repeat(40), U, "retest"))!);
  const x = deps();
  assertEquals(await handleTokenRequest(post(`t=${t}&all=1`), x.d), { status: 400, body: { ok: false, error: "invalid_token" } });
  assertEquals(x.calls, []);
});

Deno.test("the 'all' writes are today's 'all' scope: marketing_opt_out + the three reminder toggles (push not touched)", async () => {
  assertEquals(await writes("all"), ALL_WRITES);
});

Deno.test("each own-scope write matches its page line", async () => {
  const P = (values: Record<string, unknown>) => [{ table: "notification_preferences", values, col: "user_id", val: U }];
  assertEquals(await writes("updates"), [{ table: "users", values: { updates_opt_out: true }, col: "id", val: U }]);
  for (const s of ["retest", "check7", "check14"] as const) assertEquals(await writes(s), P({ retest_reminders: false }), s);
  for (const s of ["protocol", "lapsed"] as const) assertEquals(await writes(s), P({ email_reminders: false }), s);
  assertEquals(await writes("digest"), P({ weekly_digest: false }));
});
