import { assertEquals } from "jsr:@std/assert@1";
import { buildFirstChargeText, firstChargeSubject } from "../email.ts";

Deno.test("first-charge reminder uses billed annually and keeps the rest of the template", () => {
  assertEquals(firstChargeSubject("March 1, 2027"), "Your ROMRx Base beta launch trial period ends March 1, 2027");
  const text = buildFirstChargeText("Alex", "March 1, 2027", "$60", "the card on file");
  assertEquals(
    text,
    [
      "Hi Alex,",
      "",
      "Your ROMRx Base beta launch trial period ends on March 1, 2027, and your plan starts automatically. We will charge the card on file $60 for one year of ROMRx Base. Then $60, billed annually, until you cancel.",
      "",
      'Want to stop it? Cancel online anytime before March 1, 2027: https://romrx.io/app/dashboard/settings. You can also email hello@romrx.io with the subject "Cancel."',
      "",
      "Canceling ends your access right away. All sales are final. We do not refund charges already made, except where the law requires a refund.",
      "",
      "Questions? Reply to this email or write to hello@romrx.io.",
      "",
      "ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774. Full terms: https://romrx.io/legal",
    ].join("\n"),
  );
  assertEquals(text.includes("every year after") || text.includes("It renews every year"), false);
});
