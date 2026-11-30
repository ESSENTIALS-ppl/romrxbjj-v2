import { assertEquals } from "jsr:@std/assert@1";
import { type CandidateRow, eligible, planReminders } from "../logic.ts";

const SUB = "sub_123";
const MAR1 = "2027-03-01T17:00:00+00:00";

function row(over: Partial<CandidateRow> = {}): CandidateRow {
  return {
    id: "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee",
    email: "athlete@gmail.com",
    full_name: null,
    active_sport: null,
    base_status: "active",
    base_stripe_subscription_id: SUB,
    base_expiry: MAR1,
    base_cancel_at_period_end: false,
    base_canceled_at: null,
    is_test: false,
    consents: [{ stripe_subscription_id: SUB, trial_end: MAR1, amounts: [6000], offer: "base" }],
    ...over,
  };
}

Deno.test("eligible skips a family_comp grant before other reasons", () => {
  assertEquals(eligible(row({ family_comp: true })), "family_comp");
  assertEquals(eligible(row({ family_comp: true, grandfathered_at: "2026-07-03T00:00:00Z" })), "family_comp");
  assertEquals(eligible(row()), null);
  assertEquals(eligible(row({ family_comp: false })), null);
});

Deno.test("planReminders does not queue a price-line mail for a family_comp row", () => {
  const now = new Date("2027-01-15T12:00:00Z");
  const out = planReminders([row({ family_comp: true })], now);
  assertEquals(out.due, []);
  assertEquals(out.skipped.family_comp, 1);
});
