// Family-comp grants (public.family_comp). Server-only. No user-facing copy.
// Lookup fails open to "no" when the table is not there yet (migration unapplied).
// Unexpected lookup errors return "unavailable" so callers can fail closed.

export const FAMILY_COMP_STATUS = 409;
export const FAMILY_COMP_ERROR = "family_comp";

export type FamilyCompLookup = "yes" | "no" | "unavailable";

export type FamilyCompError = { code?: string; message?: string } | null;
export type FamilyCompRow = { user_id?: string } | null;

export function familyCompCheckoutBody(): { error: string; checkout_url: null } {
  return { error: FAMILY_COMP_ERROR, checkout_url: null };
}

export function isMissingFamilyCompTable(error: FamilyCompError): boolean {
  if (!error) return false;
  const code = String(error.code ?? "");
  const message = String(error.message ?? "");
  return code === "42P01" || code === "PGRST205" || /does not exist|schema cache|could not find the table/i.test(message);
}

export function interpretFamilyCompLookup(
  userId: string | null | undefined,
  result: { data: FamilyCompRow; error: FamilyCompError },
): FamilyCompLookup {
  if (!userId) return "no";
  if (result.error) {
    if (isMissingFamilyCompTable(result.error)) return "no";
    return "unavailable";
  }
  return result.data?.user_id ? "yes" : "no";
}

export function shouldHoldFamilyCompBilling(lookup: FamilyCompLookup): boolean {
  return lookup !== "no";
}

/** New or updated Stripe subscriptions for a granted user should be canceled, not stored. */
export function shouldCancelUnexpectedFamilyCompSub(
  lookup: FamilyCompLookup,
  eventType: string,
  stripeStatus?: string | null,
): boolean {
  if (!shouldHoldFamilyCompBilling(lookup)) return false;
  if (stripeStatus === "canceled") return false;
  return eventType === "checkout.session.completed" ||
    eventType === "customer.subscription.created" ||
    eventType === "customer.subscription.updated";
}

// deno-lint-ignore no-explicit-any
export async function lookupFamilyComp(supabase: any, userId: string | null | undefined): Promise<FamilyCompLookup> {
  if (!userId) return "no";
  const { data, error } = await supabase
    .from("family_comp")
    .select("user_id")
    .eq("user_id", userId)
    .is("revoked_at", null)
    .maybeSingle();
  const lookup = interpretFamilyCompLookup(userId, { data, error });
  if (lookup === "unavailable") {
    console.error("family_comp lookup unavailable", String(userId).slice(0, 8), error?.code, error?.message);
  }
  return lookup;
}

export type LoadFamilyCompIdsResult =
  | { ok: true; ids: Set<string> }
  | { ok: false; reason: string };

// deno-lint-ignore no-explicit-any
export async function loadFamilyCompIds(supabase: any): Promise<LoadFamilyCompIdsResult> {
  const { data, error } = await supabase
    .from("family_comp")
    .select("user_id")
    .is("revoked_at", null);
  if (error) {
    if (isMissingFamilyCompTable(error)) return { ok: true, ids: new Set() };
    console.error("family_comp id load failed", error?.code, error?.message);
    return { ok: false, reason: "family_comp_lookup_failed" };
  }
  const ids = new Set<string>();
  for (const row of data ?? []) {
    if (row?.user_id) ids.add(String(row.user_id));
  }
  return { ok: true, ids };
}
