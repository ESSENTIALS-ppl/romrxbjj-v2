// Run: deno test --allow-read --allow-env supabase/functions/create-checkout-session/test/yoga_pack_gate.test.ts
// Yoga staged 2026-12-27: yoga is a known pack slug, packs_gate keeps it closed (Spring 2027), and with no yoga Stripe
// price it can never create a session or charge.
import { assert, assertEquals } from "jsr:@std/assert@1";
import { packGateDecision, packsCheckoutOpen, PACKS_EARLIEST_OPEN_UNIX } from "../packs_gate.ts";

const BASE_PRICE = "price_1TpvnqDou9Iktbw0GMayhIQ7";
const src = Deno.readTextFileSync(new URL("../index.ts", import.meta.url));
const shared = Deno.readTextFileSync(new URL("../../_shared/arl_copy.ts", import.meta.url));

Deno.test("packs stay closed now, even with PACKS_CHECKOUT_OPEN=true", () => {
  assertEquals(packsCheckoutOpen("true"), false);
  assertEquals(packsCheckoutOpen("true", (PACKS_EARLIEST_OPEN_UNIX + 10) * 1000), true);
});

Deno.test("yoga pack requests are blocked by the gate while packs are closed", () => {
  assertEquals(packGateDecision("unlock", {}, BASE_PRICE).action, "block");
  assertEquals(packGateDecision("base", { pending_sport: "yoga" }, BASE_PRICE).action, "block");
  assertEquals(packGateDecision("base", { add: "yoga" }, BASE_PRICE).action, "block");
  assertEquals(packGateDecision("base", { sport: "yoga" }, BASE_PRICE).action, "block");
  // Lead-email unlock naming yoga drops the sport and continues Base-only, same as bjj / bodybuilding.
  assertEquals(packGateDecision("base", { pending_sport: "yoga", lead_token: "t" }, BASE_PRICE).action, "drop_sport");
  // Plain Base is untouched.
  assertEquals(packGateDecision("base", {}, BASE_PRICE).action, "pass");
});

Deno.test("checkout recognizes yoga and fails closed because no yoga price exists", () => {
  assert(/const PACK_SPORTS: readonly string\[\] = \["bjj", "bodybuilding", "yoga"\];/.test(src));
  assert(src.includes('if (pendingSport === "yoga") {'));
  assert(src.includes('if (token === "yoga") {'));
  assert(!/SPORT_PRICE_IDS[\s\S]{0,200}yoga:/.test(src), "no yoga Stripe price id is invented");
  // Both yoga guards return the packs_closed body.
  const guards = src.split('reason: "yoga_price_not_configured"').length - 1;
  assertEquals(guards, 2);
  assertEquals(src.split("return json(PACKS_CLOSED_STATUS, packsClosedBody());").length - 1 >= 3, true);
});

Deno.test("yoga pack name is ROMRx +Yoga and existing names are unchanged", () => {
  assert(shared.includes('yoga: "ROMRx +Yoga"'));
  assert(shared.includes('bodybuilding: "ROMRx +Bodybuilding"'));
});
