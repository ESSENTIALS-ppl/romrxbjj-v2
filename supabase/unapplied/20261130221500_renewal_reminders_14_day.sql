-- UNAPPLIED (Nov 30 2026). Not in supabase/migrations, so the Supabase CLI will not push it.
-- Needs Jim's yes before anyone applies it. Revert: 20261130221500_renewal_reminders_14_day.revert.sql (same folder).
-- Apply only with the 14-day send-renewal-reminders deploy (live v36 to the next version), never before.
--
-- public.renewal_reminders.reminder_type currently allows only 45_day, 30_day, and 2_day
-- (constraint renewal_reminders_reminder_type_check). Add 14_day so the claim insert can succeed.
-- No data change. email_sends needs no migration: email_id is free text, and the sender logs
-- renewal_{type}_{charge_date} (for example renewal_14_day_2027-03-01) in the existing columns.

alter table public.renewal_reminders
  drop constraint renewal_reminders_reminder_type_check;

alter table public.renewal_reminders
  add constraint renewal_reminders_reminder_type_check
  check (reminder_type = any (array['45_day'::text, '30_day'::text, '14_day'::text, '2_day'::text]));
