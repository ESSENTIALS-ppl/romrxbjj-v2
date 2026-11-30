// send-renewal-reminders logic (no I/O) so it can be unit tested and used for read-only dry runs.
// 14-day window added 2026-11-30 on live v36: offsets 45/30/14/2, exclusive buckets, email_sends id helper.
// v5 fix (2026-10-26): v4 only read public.users.subscription_expiry (legacy pack plan), which is empty for every
// active account, so no Base reminder would ever go out. Base billing state lives on public.users:
// base_status, base_stripe_subscription_id, base_expiry, base_cancel_at_period_end, base_canceled_at.
// The Base charge date is the Stripe trial_end recorded in public.billing_consents (Jan 1, 2027 noon ET for beta
// checkouts); base_expiry (Stripe current_period_end) is the fallback.

export type ReminderType = "45_day" | "30_day" | "14_day" | "2_day";
export const REMINDER_WINDOWS: { type: ReminderType; days: number; label: string }[] = [
  { type: "45_day", days: 45, label: "45 days" },
  { type: "30_day", days: 30, label: "30 days" },
  { type: "14_day", days: 14, label: "14 days" },
  { type: "2_day", days: 2, label: "2 days" },
];

export interface CandidateRow {
  id: string;
  email: string;
  full_name: string | null;
  active_sport: string | null;
  base_status: string | null;
  base_stripe_subscription_id: string | null;
  base_expiry: string | null;
  base_cancel_at_period_end: boolean | null;
  base_canceled_at: string | null;
  // v6 (FG-35): legacy markers. Any one of them means a legacy pack user, who is NEVER sent a Base renewal reminder.
  grandfathered_at?: string | null;
  subscription_tier?: string | null; // legacy pack tier: athlete / coach
  subscription_expiry?: string | null; // legacy pack expiry
  stripe_subscription_id?: string | null; // legacy pack Stripe subscription
  is_test: boolean; // public.is_test_account(email)
  family_comp?: boolean; // public.family_comp active grant, keyed by user_id
  consents: { stripe_subscription_id: string | null; trial_end: string | null; amounts: number[] | null; offer: string }[];
}

export interface Reminder {
  user_id: string;
  email: string;
  full_name: string | null;
  active_sport: string | null;
  type: ReminderType;
  label: string;
  days_until: number;
  charge_at: string; // ISO instant
  charge_date: string; // YYYY-MM-DD in America/New_York; stored in renewal_reminders.subscription_expiry
  amount_cents: number;
  first_charge: boolean; // D3: the charge that ends the beta launch trial period (Stacy 1518 concern 15 wording)
}

export const BASE_AMOUNT_CENTS = 6000; // locked Legal terms: $60 per year

/** Internal accounts never get reminders even if not flagged as fixtures. */
export function isInternal(email: string): boolean {
  const e = email.toLowerCase();
  return e.endsWith("@romrx.io") || e.endsWith("@romrxbjj.com") || e.endsWith("@romrxbodybuilding.com");
}

/** Calendar date in America/New_York. */
export function nyDate(d: Date): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "America/New_York", year: "numeric", month: "2-digit", day: "2-digit" }).format(d);
}

function dayDiff(fromYmd: string, toYmd: string): number {
  return Math.round((Date.parse(`${toYmd}T00:00:00Z`) - Date.parse(`${fromYmd}T00:00:00Z`)) / 86400000);
}

/** Newest due offset whose exclusive bucket still covers daysUntil. Each offset owns (previous, this]
 *  and only one is returned, so a missed cron day catches up without sending two at once.
 *  The 14-day offset splits the old 3-30 bucket: days 3-14 send 14_day (newest due), days 15-30
 *  still catch up 30_day. Without 14_day, a day-14 run would have been swallowed as 30_day. */
export function windowFor(daysUntil: number) {
  if (daysUntil < 0) return null;
  const sorted = [...REMINDER_WINDOWS].sort((a, b) => a.days - b.days);
  for (let i = 0; i < sorted.length; i++) {
    const lowerExclusive = i === 0 ? -1 : sorted[i - 1].days;
    if (daysUntil <= sorted[i].days && daysUntil > lowerExclusive) return sorted[i];
  }
  return null; // more than 45 days out
}

/** Base charge instant. D3 (2026-11-24): prefer users.base_expiry, which stripe-webhook copies from the Stripe subscription
 *  (current_period_end, then items[0], then trial_end; for a trialing sub that is Stripe's trial_end), so it follows a moved
 *  trial_end. billing_consents.trial_end (the as-disclosed record) is used only when base_expiry is NULL. */
export function chargeAt(row: CandidateRow, now: Date): { at: string; amount: number } | null {
  const mine = row.consents.filter((c) => c.stripe_subscription_id && c.stripe_subscription_id === row.base_stripe_subscription_id && c.offer !== "sport");
  const trial = mine.filter((c) => c.trial_end && Date.parse(c.trial_end) > now.getTime())
    .sort((a, b) => Date.parse(b.trial_end!) - Date.parse(a.trial_end!))[0];
  const amount = (trial ?? mine[0])?.amounts?.[0] ?? BASE_AMOUNT_CENTS;
  if (row.base_expiry) return Date.parse(row.base_expiry) > now.getTime() ? { at: new Date(row.base_expiry).toISOString(), amount } : null;
  if (trial) return { at: new Date(trial.trial_end!).toISOString(), amount };
  return null;
}

/** D3 (2026-11-24): true when this charge ends a free trial. The subscription's consent carries a trial_end and the charge
 *  falls within 180 days of it (a moved trial, e.g. Jan 1 -> Mar 1, 2027, or the late window). A yearly renewal (365 days
 *  or more after the trial ended) is not a first charge. */
export const FIRST_CHARGE_MAX_DAYS_AFTER_CONSENT_TRIAL_END = 180;
export function isFirstCharge(row: CandidateRow, chargeAtIso: string): boolean {
  const at = Date.parse(chargeAtIso);
  return row.consents.some((c) => c.stripe_subscription_id && c.stripe_subscription_id === row.base_stripe_subscription_id
    && c.offer !== "sport" && c.trial_end && at >= Date.parse(c.trial_end) - 86400000
    && at - Date.parse(c.trial_end) <= FIRST_CHARGE_MAX_DAYS_AFTER_CONSENT_TRIAL_END * 86400000);
}

/** v6 (FG-35): explicit legacy check. Does not rely on base_expiry or any date being null. */
export function legacyReason(row: CandidateRow): string | null {
  if (row.grandfathered_at) return "legacy_grandfathered";
  const tier = String(row.subscription_tier ?? "").toLowerCase();
  if (tier === "athlete" || tier === "coach") return "legacy_tier";
  if (row.subscription_expiry) return "legacy_pack_expiry";
  if (row.stripe_subscription_id) return "legacy_pack_subscription";
  return null;
}

export function eligible(row: CandidateRow): string | null {
  if (row.family_comp) return "family_comp";
  const legacy = legacyReason(row);
  if (legacy) return legacy; // checked first, before any Base field
  if (row.base_status !== "active") return "base_not_active";
  if (!row.base_stripe_subscription_id) return "no_stripe_subscription"; // nothing will be charged
  if (row.base_cancel_at_period_end || row.base_canceled_at) return "canceling";
  if (row.is_test) return "test_fixture";
  if (isInternal(row.email)) return "internal";
  return null;
}

export function planReminders(rows: CandidateRow[], now: Date): { due: Reminder[]; skipped: Record<string, number> } {
  const due: Reminder[] = [];
  const skipped: Record<string, number> = {};
  const today = nyDate(now);
  for (const r of rows) {
    const why = eligible(r);
    if (why) { skipped[why] = (skipped[why] ?? 0) + 1; continue; }
    const c = chargeAt(r, now);
    if (!c) { skipped.no_future_charge_date = (skipped.no_future_charge_date ?? 0) + 1; continue; }
    const chargeDate = nyDate(new Date(c.at));
    const daysUntil = dayDiff(today, chargeDate);
    const w = windowFor(daysUntil);
    if (!w) { skipped.not_in_window = (skipped.not_in_window ?? 0) + 1; continue; }
    due.push({ user_id: r.id, email: r.email, full_name: r.full_name, active_sport: r.active_sport, type: w.type, label: w.label,
      days_until: daysUntil, charge_at: c.at, charge_date: chargeDate, amount_cents: c.amount, first_charge: isFirstCharge(r, c.at) });
  }
  return { due, skipped };
}

export function maskEmail(e: string): string {
  const [u, d] = e.split("@");
  return `${u.slice(0, 2)}***@${d ?? ""}`;
}

/** "$60" (P6 {price}). */
export function formatUsd(cents: number): string {
  const d = cents / 100;
  return `$${Number.isInteger(d) ? d : d.toFixed(2)}`;
}

export function formatUsdYear(cents: number): string {
  const d = cents / 100;
  return `$${Number.isInteger(d) ? d : d.toFixed(2)}/yr`;
}

/** email_sends.email_id: one ledger row per user (table PK), offset, and charge date (YYYY-MM-DD in America/New_York). */
export function renewalEmailId(type: ReminderType, chargeDate: string): string {
  return `renewal_${type}_${chargeDate}`;
}

export function renewalSendRow(userId: string, type: ReminderType, chargeDate: string): { user_id: string; email_id: string } {
  return { user_id: userId, email_id: renewalEmailId(type, chargeDate) };
}

/** Fail-safe flag reader (Grant Nov 2 2026): sends are ON only when RENEWAL_BASE_SEND is exactly the lowercase string "on". Unset, "", "ON", "true", "1" are OFF. */
export function sendEnabled(v: string | undefined | null): boolean { return v === "on"; }
