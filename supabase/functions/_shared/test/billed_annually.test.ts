import { assertEquals } from "jsr:@std/assert@1";
import {
  ARL_ACK_VERSION,
  ARL_CONSENT_TEXT,
  ARL_DISCLOSURE_VERSION,
  ackLines,
  ackSportLines,
  disclosureBase,
  disclosureCombo,
  disclosureSport,
  disclosureSportPaid,
} from "../arl_copy.ts";

const CANCEL = "Cancel online anytime in Settings at https://romrx.io/app/dashboard/settings, or email hello@romrx.io.";
const CANCEL_BEFORE = "Cancel before March 1, 2027 and you pay nothing.";
const CANCELING = "Canceling ends your access right away and stops future charges.";
const REFUND = "All sales are final. We do not refund charges already made, except where the law requires a refund.";
const NOTICE = "We will email you before your first charge and before each yearly renewal.";
const PRICE_NOTICE = "We will tell you before any price change.";

Deno.test("versions bumped to v6 for the Base wording change", () => {
  assertEquals(ARL_DISCLOSURE_VERSION, "ca-arl-3b-2027-03-01-v6");
  assertEquals(ARL_ACK_VERSION, "ca-arl-3c-2027-03-01-v6");
});

Deno.test("consent box text is unchanged (proposal only, not wired)", () => {
  assertEquals(ARL_CONSENT_TEXT, "I agree that my plan renews automatically at the price shown until I cancel.");
});

Deno.test("disclosureBase uses billed-annually wording and keeps cancel, refund, and notice lines", () => {
  const s = disclosureBase("$60");
  assertEquals(
    s,
    "ROMRx Base is free until March 1, 2027, our beta launch trial period. Then $60, billed annually starting March 1, 2027, until you cancel. Your plan renews automatically for one year at a time. " +
      `${CANCEL} ${CANCEL_BEFORE} ${CANCELING} ${REFUND} ${NOTICE}`,
  );
  assertEquals(s.includes("every year after"), false);
});

Deno.test("Base receipt renewal line is billed annually and keeps the price-change notice", () => {
  const lines = ackLines("$60");
  assertEquals(lines[3], "Renewal: Then $60, billed annually, until you cancel. We will tell you before any price change.");
  assertEquals(lines[3].endsWith(PRICE_NOTICE), true);
  assertEquals(lines[4], "How to cancel: cancel online anytime at https://romrx.io/app/dashboard/settings or in the app under Settings > Subscription > Cancel subscription. You can also email hello@romrx.io with the subject \"Cancel.\"");
  assertEquals(lines[5], "Cancel before March 1, 2027 and you will not be charged anything.");
  assertEquals(lines[6], "When you cancel: your access ends right away and you will not be charged again. All sales are final. We do not refund charges already made, except where the law requires a refund.");
  assertEquals(lines.join("\n").includes("every year after"), false);
});

Deno.test("dormant pack disclosure and ack strings are unchanged from live v5", () => {
  assertEquals(
    disclosureCombo("$60", "$149", "ROMRx+BJJ"),
    "Free through December 31, 2026. Then $60 per year for Base plus $149 per year for ROMRx+BJJ, charged to your card on January 1, 2027 and every year after until you cancel. Cancel online anytime in Settings. Canceling ends your access right away. Cancel before January 1, 2027 and you pay nothing.",
  );
  assertEquals(
    disclosureSport("$149", "ROMRx+BJJ"),
    "Free through December 31, 2026. Then $149 per year for ROMRx+BJJ, charged to your card on January 1, 2027 and every year after until you cancel. Cancel online anytime in Settings. Canceling ends your access right away. Cancel before January 1, 2027 and you pay nothing.",
  );
  assertEquals(
    disclosureSportPaid("$149", "ROMRx+BJJ"),
    "$149 per year for ROMRx+BJJ, charged to your card today and every year after until you cancel. Cancel online anytime in Settings. Canceling ends your access right away.",
  );
  const combo = ackLines("$60", "ROMRx+BJJ", "$149");
  assertEquals(combo[3], "Renewal: your plan renews automatically every year at the same price until you cancel. We will tell you before any price change.");
  const sport = ackSportLines("$149", "ROMRx+BJJ", true, true);
  assertEquals(sport.some((l) => l === "Renewal: your ROMRx+BJJ renews automatically every year at the same price until you cancel. We will tell you before any price change."), true);
});
