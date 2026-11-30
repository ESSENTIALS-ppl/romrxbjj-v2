import { assertEquals } from "jsr:@std/assert@1";
import {
  FAMILY_COMP_ERROR,
  FAMILY_COMP_STATUS,
  familyCompCheckoutBody,
  interpretFamilyCompLookup,
  isMissingFamilyCompTable,
  shouldCancelUnexpectedFamilyCompSub,
  shouldHoldFamilyCompBilling,
} from "../family_comp.ts";

Deno.test("interpretFamilyCompLookup: no user, no row, grant, missing table, other error", () => {
  assertEquals(interpretFamilyCompLookup(null, { data: null, error: null }), "no");
  assertEquals(interpretFamilyCompLookup("u1", { data: null, error: null }), "no");
  assertEquals(interpretFamilyCompLookup("u1", { data: { user_id: "u1" }, error: null }), "yes");
  assertEquals(interpretFamilyCompLookup("u1", { data: null, error: { code: "42P01", message: "relation family_comp does not exist" } }), "no");
  assertEquals(interpretFamilyCompLookup("u1", { data: null, error: { code: "PGRST205", message: "could not find the table" } }), "no");
  assertEquals(interpretFamilyCompLookup("u1", { data: null, error: { code: "42501", message: "permission denied" } }), "unavailable");
});

Deno.test("isMissingFamilyCompTable only matches a missing relation", () => {
  assertEquals(isMissingFamilyCompTable(null), false);
  assertEquals(isMissingFamilyCompTable({ code: "42P01" }), true);
  assertEquals(isMissingFamilyCompTable({ code: "42501", message: "permission denied" }), false);
});

Deno.test("checkout body is a machine code only, no sentence", () => {
  assertEquals(FAMILY_COMP_STATUS, 409);
  assertEquals(familyCompCheckoutBody(), { error: FAMILY_COMP_ERROR, checkout_url: null });
  assertEquals(FAMILY_COMP_ERROR, "family_comp");
});

Deno.test("billing hold and unexpected-sub cancel decisions", () => {
  assertEquals(shouldHoldFamilyCompBilling("no"), false);
  assertEquals(shouldHoldFamilyCompBilling("yes"), true);
  assertEquals(shouldHoldFamilyCompBilling("unavailable"), true);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("no", "checkout.session.completed"), false);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "checkout.session.completed"), true);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "customer.subscription.created"), true);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "customer.subscription.updated", "trialing"), true);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "customer.subscription.updated", "canceled"), false);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "customer.subscription.deleted"), false);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("yes", "invoice.payment_failed"), false);
  assertEquals(shouldCancelUnexpectedFamilyCompSub("unavailable", "checkout.session.completed"), true);
});
