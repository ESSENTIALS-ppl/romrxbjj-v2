// Shared "updates only" contract (2026-11-30). Run: deno test --allow-read supabase/functions/_shared/updates_optout.test.ts
import { assert, assertEquals } from "jsr:@std/assert@1";
import { BASE_CONFIRM_PAGE, mintUpdatesToken, UNSUB_FUNCTION_URL, UPDATES_OPT_OUT_COLUMN, UPDATES_SCOPE, updatesBlocked, updatesLinks } from "./updates_optout.ts";
import { SCOPES, SCOPE_SETTING, verifyUnsubToken } from "./unsub_token.ts";

const U = "33333333-3333-4333-8333-333333333333";
const SECRET = "c".repeat(40);

Deno.test("contract constants", () => {
  assertEquals(UPDATES_SCOPE, "updates");
  assertEquals(UPDATES_OPT_OUT_COLUMN, "updates_opt_out");
  assert(SCOPES.includes(UPDATES_SCOPE));
  assertEquals(Object.prototype.hasOwnProperty.call(SCOPE_SETTING, UPDATES_SCOPE), false, "updates maps to no reminder toggle");
});
Deno.test("mint: verifies as the updates scope; fails closed without a secret", async () => {
  const t = await mintUpdatesToken(SECRET, U);
  assertEquals(await verifyUnsubToken(SECRET, t), { userId: U, scope: "updates" });
  assertEquals(await mintUpdatesToken(undefined, U), null);
  assertEquals(await mintUpdatesToken("short", U), null);
});
Deno.test("links: footer confirm page + one-click header, same shape as lifecycle-emails", () => {
  const l = updatesLinks("TOK");
  assertEquals(l.off, `${BASE_CONFIRM_PAGE}?t=TOK`);
  assertEquals(l.oneClick, `${UNSUB_FUNCTION_URL}?t=TOK&b=base`);
  assertEquals(l.headers, { "List-Unsubscribe": `<${UNSUB_FUNCTION_URL}?t=TOK&b=base>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" });
});
Deno.test("sender skip rule: updates_opt_out OR marketing_opt_out", () => {
  assertEquals(updatesBlocked({ marketing_opt_out: false, updates_opt_out: false }), false);
  assertEquals(updatesBlocked({ marketing_opt_out: null, updates_opt_out: null }), false);
  assertEquals(updatesBlocked({ marketing_opt_out: true, updates_opt_out: false }), true);
  assertEquals(updatesBlocked({ marketing_opt_out: false, updates_opt_out: true }), true);
});
Deno.test("bundled copies stay byte-identical to the canonical _shared files", async () => {
  const here = (f: string) => new URL(`./${f}`, import.meta.url);
  for (const fn of ["unsubscribe", "features-update-email"]) {
    for (const f of ["unsub_token.ts", "updates_optout.ts"]) {
      const copy = new URL(`../${fn}/_shared/${f}`, import.meta.url);
      let c: string | null = null;
      try { c = await Deno.readTextFile(copy); } catch { c = null; }
      if (c === null) continue; // a function that does not bundle this file
      assertEquals(c, await Deno.readTextFile(here(f)), `${fn}/_shared/${f} drifted from _shared/${f}`);
    }
  }
});
