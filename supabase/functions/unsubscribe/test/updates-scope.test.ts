// updates scope (2026-11-30, features update email, BUILD ONLY). An "updates" token switches off product update emails only.
import { assert, assertEquals, assertRejects } from "jsr:@std/assert@1";
import { SCOPES, SCOPE_SETTING, signUnsubToken, verifyUnsubToken } from "../_shared/unsub_token.ts";
import { handleTokenRequest, ONE_CLICK_BODY } from "../source/token_path.ts";
import { applyOptOut } from "../source/apply.ts";

const U = "22222222-2222-4222-8222-222222222222";
const SECRET = "u".repeat(40);

type Call = { table: string; values: Record<string, unknown>; col: string; val: string };
function fakeAdmin(fail: string | null = null) {
  const calls: Call[] = [];
  return {
    calls,
    from(table: string) {
      return {
        update(values: Record<string, unknown>) {
          return {
            eq(col: string, val: string) {
              return {
                select(_c: string) {
                  calls.push({ table, values, col, val });
                  return Promise.resolve(fail === table ? { data: null, error: { message: "x" } } : { data: [{ id: "r" }], error: null });
                },
              };
            },
          };
        },
      };
    },
  };
}

Deno.test("updates is a signable, verifiable scope with no settings toggle", async () => {
  assert(SCOPES.includes("updates"));
  assertEquals(Object.prototype.hasOwnProperty.call(SCOPE_SETTING, "updates"), false);
  const t = await signUnsubToken(SECRET, U, "updates");
  assertEquals(await verifyUnsubToken(SECRET, t), { userId: U, scope: "updates" });
  assertEquals(await verifyUnsubToken("w".repeat(40), t), null);
});

Deno.test("updates apply sets ONLY users.updates_opt_out (no marketing_opt_out, no reminder toggles)", async () => {
  const a = fakeAdmin();
  assertEquals(await applyOptOut(a, U, "updates"), 1);
  assertEquals(a.calls, [{ table: "users", values: { updates_opt_out: true }, col: "id", val: U }]);
});

Deno.test("existing scopes unchanged: all = marketing_opt_out + 3 toggles; digest = weekly_digest only; lapsed = email_reminders", async () => {
  const all = fakeAdmin(); await applyOptOut(all, U, "all");
  assertEquals(all.calls, [
    { table: "users", values: { marketing_opt_out: true }, col: "id", val: U },
    { table: "notification_preferences", values: { retest_reminders: false, email_reminders: false, weekly_digest: false }, col: "user_id", val: U },
  ]);
  const dg = fakeAdmin(); await applyOptOut(dg, U, "digest");
  assertEquals(dg.calls, [{ table: "notification_preferences", values: { weekly_digest: false }, col: "user_id", val: U }]);
  const lp = fakeAdmin(); await applyOptOut(lp, U, "lapsed");
  assertEquals(lp.calls, [{ table: "notification_preferences", values: { email_reminders: false }, col: "user_id", val: U }]);
  const c7 = fakeAdmin(); await applyOptOut(c7, U, "check7");
  assertEquals(c7.calls, [{ table: "notification_preferences", values: { retest_reminders: false }, col: "user_id", val: U }]);
});

Deno.test("updates apply write error throws (caller answers 503, never a false success)", async () => {
  await assertRejects(() => applyOptOut(fakeAdmin("users"), U, "updates"));
});

Deno.test("one-click POST with an updates token applies the updates scope; GET applies nothing", async () => {
  const t = (await signUnsubToken(SECRET, U, "updates"))!;
  const calls: string[] = [];
  const deps = { secret: SECRET, apply: (u: string, s: string) => { calls.push(`apply:${u}:${s}`); return Promise.resolve(1); }, log: (u: string, s: string) => { calls.push(`log:${u}:${s}`); return Promise.resolve(); } };
  const g = await handleTokenRequest(new Request(`https://x.test/unsubscribe?t=${t}&b=base`, { method: "GET" }), deps);
  assertEquals(g?.status, 302);
  assertEquals(g?.redirect, `https://romrx.io/app/unsubscribe?t=${encodeURIComponent(t)}`);
  assertEquals(calls.length, 0);
  const p = await handleTokenRequest(new Request(`https://x.test/unsubscribe?t=${t}`, { method: "POST", body: ONE_CLICK_BODY }), deps);
  assertEquals(p, { status: 200, body: { ok: true } });
  assertEquals(calls, [`apply:${U}:updates`, `log:${U}:updates`]);
});
