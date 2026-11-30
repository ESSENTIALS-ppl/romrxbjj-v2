import { assertEquals } from "jsr:@std/assert@1";

const root = new URL("../../../../", import.meta.url);

Deno.test("checkout, webhook, and reminders call the family_comp helpers", () => {
  const checkout = Deno.readTextFileSync(new URL("./supabase/functions/create-checkout-session/index.ts", root));
  const webhook = Deno.readTextFileSync(new URL("./supabase/functions/stripe-webhook/index.ts", root));
  const reminders = Deno.readTextFileSync(new URL("./supabase/functions/send-renewal-reminders/index.ts", root));
  const logic = Deno.readTextFileSync(new URL("./supabase/functions/send-renewal-reminders/logic.ts", root));
  assertEquals(checkout.includes("refuseFamilyComp"), true);
  assertEquals(checkout.includes('mode === "base"') && checkout.includes("refuseFamilyComp(admin, body.user_id)"), true);
  assertEquals(checkout.includes("refuseFamilyComp(admin, userId)"), true);
  assertEquals((checkout.match(/refuseFamilyComp\(/g) ?? []).length >= 4, true);
  assertEquals(webhook.includes("familyCompHold"), true);
  assertEquals((webhook.match(/familyCompHold\(/g) ?? []).length >= 12, true);
  assertEquals(reminders.includes("loadFamilyCompIds"), true);
  assertEquals(reminders.includes("family_comp: comps.ids.has(u.id)"), true);
  assertEquals(logic.includes('if (row.family_comp) return "family_comp"'), true);
});
