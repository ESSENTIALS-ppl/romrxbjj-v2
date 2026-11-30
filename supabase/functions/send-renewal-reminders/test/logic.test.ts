import { assertEquals } from "jsr:@std/assert@1";
import {
  type CandidateRow,
  chargeAt,
  eligible,
  isFirstCharge,
  legacyReason,
  maskEmail,
  nyDate,
  planReminders,
  renewalEmailId,
  renewalSendRow,
  sendEnabled,
  windowFor,
} from "../logic.ts";

const SUB = "sub_123";
// March 1, 2027 12:00 ET (EST, UTC-5). First Base charge date after the trial move.
const MAR1 = "2027-03-01T17:00:00+00:00";
// January 1, 2027 12:00 ET, kept on some consent rows after the trial moved.
const JAN1 = "2027-01-01T17:00:00+00:00";

function row(over: Partial<CandidateRow> = {}): CandidateRow {
  return {
    id: "u1",
    email: "athlete@gmail.com",
    full_name: "Pat Lee",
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

// Daily cron is 7:00 AM ET = 12:00 UTC while Eastern is on standard time.
const at = (ymd: string) => new Date(`${ymd}T12:00:00Z`);

function typesOn(ymd: string, rows: CandidateRow[] = [row()]): string[] {
  return planReminders(rows, at(ymd)).due.map((d) => d.type);
}

Deno.test("Mar 1 schedule: 45-day on Jan 15, 30-day on Jan 30, 14-day on Feb 15, 2-day on Feb 27", () => {
  const jan15 = planReminders([row()], at("2027-01-15"));
  assertEquals(jan15.due.length, 1);
  assertEquals(jan15.due[0].type, "45_day");
  assertEquals(jan15.due[0].label, "45 days");
  assertEquals(jan15.due[0].days_until, 45);
  assertEquals(jan15.due[0].charge_date, "2027-03-01");
  assertEquals(jan15.due[0].amount_cents, 6000);
  assertEquals(jan15.due[0].first_charge, true);

  const jan30 = planReminders([row()], at("2027-01-30"));
  assertEquals(jan30.due[0].type, "30_day");
  assertEquals(jan30.due[0].days_until, 30);

  const feb15 = planReminders([row()], at("2027-02-15"));
  assertEquals(feb15.due.length, 1);
  assertEquals(feb15.due[0].type, "14_day");
  assertEquals(feb15.due[0].label, "14 days");
  assertEquals(feb15.due[0].days_until, 14);
  assertEquals(feb15.due[0].charge_date, "2027-03-01");
  assertEquals(feb15.due[0].first_charge, true);

  const feb27 = planReminders([row()], at("2027-02-27"));
  assertEquals(feb27.due[0].type, "2_day");
  assertEquals(feb27.due[0].days_until, 2);
});

Deno.test("nothing due the day before each Mar 1 offset", () => {
  assertEquals(typesOn("2027-01-14"), []); // 46 days
  assertEquals(typesOn("2026-11-16"), []); // well before the 45-day window
});

Deno.test("window boundaries: 14-day splits the old 3-30 bucket", () => {
  assertEquals(windowFor(46), null);
  assertEquals(windowFor(45)?.type, "45_day");
  assertEquals(windowFor(31)?.type, "45_day");
  assertEquals(windowFor(30)?.type, "30_day");
  assertEquals(windowFor(15)?.type, "30_day");
  assertEquals(windowFor(14)?.type, "14_day");
  assertEquals(windowFor(3)?.type, "14_day");
  assertEquals(windowFor(2)?.type, "2_day");
  assertEquals(windowFor(0)?.type, "2_day");
  assertEquals(windowFor(-1), null);
});

Deno.test("missed cron day catches up with the newest due offset, never two", () => {
  // Missed Jan 15 (45-day): Jan 16 is still in the 45-day bucket.
  assertEquals(typesOn("2027-01-16"), ["45_day"]);
  // Missed Jan 30 (30-day): Jan 31 through Feb 14 stay 30_day; Feb 15 becomes 14_day (newest due).
  assertEquals(typesOn("2027-01-31"), ["30_day"]);
  assertEquals(typesOn("2027-02-14"), ["30_day"]);
  assertEquals(typesOn("2027-02-15"), ["14_day"]);
  // Missed Feb 15 (14-day): Feb 16 through Feb 26 stay 14_day; Feb 27 becomes 2_day.
  assertEquals(typesOn("2027-02-16"), ["14_day"]);
  assertEquals(typesOn("2027-02-26"), ["14_day"]);
  assertEquals(typesOn("2027-02-27"), ["2_day"]);
  assertEquals(typesOn("2027-02-28"), ["2_day"]);
  // A day-14 run is not swallowed as 30_day.
  assertEquals(planReminders([row()], at("2027-02-15")).due.map((d) => d.type), ["14_day"]);
});

Deno.test("one user is due at most one offset on any day", () => {
  for (const ymd of ["2027-01-15", "2027-01-30", "2027-02-14", "2027-02-15", "2027-02-20", "2027-02-27", "2027-03-01"]) {
    const due = planReminders([row()], at(ymd)).due;
    assertEquals(due.length <= 1, true, ymd);
  }
});

Deno.test("late unlock: newest due offset for a Mar 1 charge, mid-window start", () => {
  // Unlocked Feb 20 (9 days out): 14_day catch-up, not 30_day and not skipped.
  const feb20 = planReminders([row()], at("2027-02-20"));
  assertEquals(feb20.due.map((d) => d.type), ["14_day"]);
  assertEquals(feb20.due[0].days_until, 9);
  // Unlocked Feb 28 (1 day out): 2_day wins.
  assertEquals(typesOn("2027-02-28"), ["2_day"]);
});

Deno.test("late unlock: charge date itself moved later than Mar 1", () => {
  // Unlocked later, so the first charge is Mar 15. On Feb 15 that is 28 days out: 30_day catch-up.
  const moved = row({
    base_expiry: "2027-03-15T16:00:00+00:00",
    consents: [{ stripe_subscription_id: SUB, trial_end: "2027-03-15T16:00:00+00:00", amounts: [6000], offer: "base" }],
  });
  const feb15 = planReminders([moved], at("2027-02-15"));
  assertEquals(feb15.due[0].type, "30_day");
  assertEquals(feb15.due[0].charge_date, "2027-03-15");
  assertEquals(feb15.due[0].days_until, 28);
  // On Mar 1 that is 14 days out: 14_day.
  const mar1 = planReminders([moved], at("2027-03-01"));
  assertEquals(mar1.due[0].type, "14_day");
  assertEquals(mar1.due[0].days_until, 14);
  assertEquals(mar1.due[0].first_charge, true);
});

Deno.test("first_charge stays true when consent trial_end is still Jan 1 and base_expiry is Mar 1", () => {
  const r = row({
    base_expiry: MAR1,
    consents: [{ stripe_subscription_id: SUB, trial_end: JAN1, amounts: [6000], offer: "base" }],
  });
  assertEquals(isFirstCharge(r, MAR1), true);
  assertEquals(planReminders([r], at("2027-02-15")).due[0].first_charge, true);
  // A yearly renewal a year later is not a first charge.
  const next = "2028-03-01T17:00:00+00:00";
  assertEquals(isFirstCharge(r, next), false);
});

Deno.test("test fixtures, internal, legacy, and canceling accounts are skipped", () => {
  assertEquals(eligible(row({ is_test: true })), "test_fixture");
  assertEquals(eligible(row({ email: "jim+x@romrx.io" })), "internal");
  assertEquals(eligible(row({ email: "a@ROMRX.IO" })), "internal");
  assertEquals(eligible(row({ email: "x@romrxbjj.com" })), "internal");
  assertEquals(eligible(row({ email: "x@romrxbodybuilding.com" })), "internal");
  assertEquals(eligible(row({ base_cancel_at_period_end: true })), "canceling");
  assertEquals(eligible(row({ base_canceled_at: "2026-10-01T00:00:00Z" })), "canceling");
  assertEquals(eligible(row({ base_status: "inactive" })), "base_not_active");
  assertEquals(eligible(row({ base_stripe_subscription_id: null })), "no_stripe_subscription");
  assertEquals(eligible(row({ grandfathered_at: "2026-09-01T00:00:00Z" })), "legacy_grandfathered");
  assertEquals(eligible(row({ subscription_tier: "athlete" })), "legacy_tier");
  assertEquals(eligible(row({ subscription_tier: "Coach" })), "legacy_tier");
  assertEquals(eligible(row({ subscription_expiry: "2027-05-01T00:00:00Z" })), "legacy_pack_expiry");
  assertEquals(eligible(row({ stripe_subscription_id: "sub_legacy" })), "legacy_pack_subscription");
  assertEquals(legacyReason(row({ subscription_tier: "free" })), null);
  assertEquals(legacyReason(row()), null);
  assertEquals(planReminders([
    row({ is_test: true }),
    row({ email: "me@romrx.io" }),
    row({ grandfathered_at: "2026-09-01T00:00:00Z" }),
    row({ base_cancel_at_period_end: true }),
  ], at("2027-02-15")).due.length, 0);
});

Deno.test("roster dry run on Feb 15: only the real Base subscriber is due the 14-day reminder", () => {
  const consent = (sub: string) => [{ stripe_subscription_id: sub, trial_end: MAR1, amounts: [6000], offer: "base" }];
  const roster: CandidateRow[] = [
    row({ id: "real1", email: "real1@example.test", base_stripe_subscription_id: "s1", consents: consent("s1") }),
    row({ id: "gf", email: "gf@example.test", base_stripe_subscription_id: "s2", grandfathered_at: "2026-09-01T00:00:00Z", consents: consent("s2") }),
    row({ id: "fixture", email: "fx@example.test", is_test: true, base_stripe_subscription_id: "s3", consents: consent("s3") }),
    row({ id: "internal", email: "me@romrx.io", base_stripe_subscription_id: "s4", consents: consent("s4") }),
    row({ id: "canceling", email: "c@example.test", base_stripe_subscription_id: "s5", base_cancel_at_period_end: true, consents: consent("s5") }),
  ];
  const { due, skipped } = planReminders(roster, at("2027-02-15"));
  assertEquals(due.map((d) => d.user_id), ["real1"]);
  assertEquals(due[0].type, "14_day");
  assertEquals(skipped.legacy_grandfathered, 1);
  assertEquals(skipped.test_fixture, 1);
  assertEquals(skipped.internal, 1);
  assertEquals(skipped.canceling, 1);
});

Deno.test("chargeAt prefers base_expiry over a stale consent trial_end", () => {
  const r = row({
    base_expiry: MAR1,
    consents: [{ stripe_subscription_id: SUB, trial_end: JAN1, amounts: [6000], offer: "base" }],
  });
  assertEquals(chargeAt(r, at("2027-02-15"))?.at, "2027-03-01T17:00:00.000Z");
  assertEquals(nyDate(new Date(MAR1)), "2027-03-01");
});

Deno.test("consent for a different subscription is ignored when base_expiry is empty", () => {
  const r = row({
    base_expiry: null,
    consents: [{ stripe_subscription_id: "sub_other", trial_end: MAR1, amounts: [6000], offer: "base" }],
  });
  assertEquals(chargeAt(r, at("2027-02-15")), null);
});

Deno.test("email_sends id is per offset and charge date (existing columns only)", () => {
  assertEquals(renewalEmailId("14_day", "2027-03-01"), "renewal_14_day_2027-03-01");
  assertEquals(renewalEmailId("30_day", "2027-03-01"), "renewal_30_day_2027-03-01");
  assertEquals(renewalEmailId("14_day", "2028-03-01"), "renewal_14_day_2028-03-01");
  assertEquals(renewalSendRow("u1", "14_day", "2027-03-01"), { user_id: "u1", email_id: "renewal_14_day_2027-03-01" });
});

Deno.test("RENEWAL_BASE_SEND: only exactly 'on' turns real sends on", () => {
  for (const v of [undefined, null, "", "ON", "On", "true", "1", "yes", " on", "on ", "off"]) {
    assertEquals(sendEnabled(v as string | undefined), false, `value ${JSON.stringify(v)}`);
  }
  assertEquals(sendEnabled("on"), true);
});

Deno.test("mask email", () => assertEquals(maskEmail("athlete@gmail.com"), "at***@gmail.com"));
