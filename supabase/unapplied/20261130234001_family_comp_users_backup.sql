-- READ-ONLY SNAPSHOT of billing columns for the two family-comp user ids.
-- Captured Monday Nov 30, 2026, 5:26 PM ET (America/New_York) via a read-only select.
-- No names and no emails. This file was not applied. The seed does not change these rows.
-- Restore only if a later change mutates the rows, and only with Jim's yes.

-- id 64356ecc...
-- portal_role=athlete, subscription_status=active, subscription_expiry=null,
-- stripe_customer_id=null, subscription_tier=athlete, active_sport=bodybuilding,
-- sports_enabled={general,bodybuilding}, active_bb_tier=beginner,
-- stripe_subscription_id=null, paywall_frozen_until=null,
-- grandfathered_at=2026-07-03 01:48:47.405717+00, base_status=active,
-- base_stripe_subscription_id=null, base_expiry=2027-07-07 00:00:00+00,
-- base_cancel_at_period_end=false, base_cancel_at=null, base_canceled_at=null,
-- created_at=2026-06-17 16:55:09.120597+00, updated_at=2026-07-07 13:41:58.775844+00

-- id f6fc91d5...
-- portal_role=athlete, subscription_status=active, subscription_expiry=null,
-- stripe_customer_id=null, subscription_tier=athlete, active_sport=general,
-- sports_enabled={general}, active_bb_tier=null,
-- stripe_subscription_id=null, paywall_frozen_until=null,
-- grandfathered_at=2026-07-07 14:12:33.74834+00, base_status=active,
-- base_stripe_subscription_id=null, base_expiry=2027-07-07 00:00:00+00,
-- base_cancel_at_period_end=false, base_cancel_at=null, base_canceled_at=null,
-- created_at=2026-02-14 00:00:00+00, updated_at=2026-09-07 00:04:15.986542+00

UPDATE public.users SET
  portal_role = 'athlete',
  subscription_status = 'active',
  subscription_expiry = NULL,
  stripe_customer_id = NULL,
  subscription_tier = 'athlete',
  active_sport = 'bodybuilding',
  sports_enabled = ARRAY['general','bodybuilding']::text[],
  active_bb_tier = 'beginner',
  stripe_subscription_id = NULL,
  paywall_frozen_until = NULL,
  grandfathered_at = '2026-07-03 01:48:47.405717+00',
  base_status = 'active',
  base_stripe_subscription_id = NULL,
  base_expiry = '2027-07-07 00:00:00+00',
  base_cancel_at_period_end = false,
  base_cancel_at = NULL,
  base_canceled_at = NULL
WHERE id = '64356ecc-07f3-469a-820c-460ce0c01bba';

UPDATE public.users SET
  portal_role = 'athlete',
  subscription_status = 'active',
  subscription_expiry = NULL,
  stripe_customer_id = NULL,
  subscription_tier = 'athlete',
  active_sport = 'general',
  sports_enabled = ARRAY['general']::text[],
  active_bb_tier = NULL,
  stripe_subscription_id = NULL,
  paywall_frozen_until = NULL,
  grandfathered_at = '2026-07-07 14:12:33.74834+00',
  base_status = 'active',
  base_stripe_subscription_id = NULL,
  base_expiry = '2027-07-07 00:00:00+00',
  base_cancel_at_period_end = false,
  base_cancel_at = NULL,
  base_canceled_at = NULL
WHERE id = 'f6fc91d5-692f-48a0-9602-76ddeeeeaa80';
