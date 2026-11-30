import { assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import {
  BRAND_BASE,
  buildBaseText,
  buildFirstChargeText,
  firstChargeSubject,
  subjectFor,
} from "../email.ts";
import { formatUsd, formatUsdYear } from "../logic.ts";

const DATE = "March 1, 2027";
const PRICE = formatUsd(6000); // $60
const PRICE_YR = formatUsdYear(6000); // $60/yr
const SAMPLE = "alex@example.com";

Deno.test("14-day first-charge subject and text (Mar 1, same template as 45/30/2)", () => {
  assertEquals(firstChargeSubject(DATE), "Your ROMRx Base beta launch trial period ends March 1, 2027");
  const text = buildFirstChargeText("Alex", DATE, PRICE, "the card on file");
  const expected = [
    "Hi Alex,",
    "",
    "Your ROMRx Base beta launch trial period ends on March 1, 2027, and your plan starts automatically. We will charge the card on file $60 for one year of ROMRx Base. It renews every year at $60 until you cancel.",
    "",
    'Want to stop it? Cancel online anytime before March 1, 2027: https://romrx.io/app/dashboard/settings. You can also email hello@romrx.io with the subject "Cancel."',
    "",
    "Canceling ends your access right away. All sales are final. We do not refund charges already made, except where the law requires a refund.",
    "",
    "Questions? Reply to this email or write to hello@romrx.io.",
    "",
    "ROMRx LLC, 6605 Longshore Street, Suite 240, Dublin, OH 43017-2774. Full terms: https://romrx.io/legal",
  ].join("\n");
  assertEquals(text, expected);
  // Same words as the 45-day first-charge send; only date, amount, and card fill in.
  assertEquals(text, buildFirstChargeText("Alex", DATE, PRICE, "the card on file"));
});

Deno.test("14-day regular Base renewal subject and text (not a first charge)", () => {
  assertEquals(subjectFor(BRAND_BASE, 14, "14 days"), "Your ROMRx Base membership renews in 14 days");
  const text = buildBaseText("Alex", "ROMRx Base", PRICE_YR, 14, DATE, "14 days", SAMPLE);
  assertStringIncludes(text, "Renewal in 14 days");
  assertStringIncludes(text, "As required by law, we are notifying you that your ROMRx Base membership renews on March 1, 2027. You will be charged $60/yr unless you cancel before that date.");
  assertStringIncludes(text, "Plan: ROMRx Base");
  assertStringIncludes(text, "Renewal date: March 1, 2027");
  assertStringIncludes(text, "Amount: $60/yr");
  assertStringIncludes(text, "Manage Subscription: https://romrx.io/app/dashboard/settings");
});

Deno.test("user copy has no em dashes", () => {
  const first = buildFirstChargeText("Alex", DATE, PRICE, "the card on file");
  const regular = buildBaseText("Alex", "ROMRx Base", PRICE_YR, 14, DATE, "14 days", SAMPLE);
  const subject = subjectFor(BRAND_BASE, 14, "14 days") + firstChargeSubject(DATE);
  for (const s of [first, regular, subject]) {
    assertEquals(s.includes("\u2014"), false);
    assertEquals(s.includes("\u2013"), false);
  }
});
