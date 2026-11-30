-- Manual revert for 20261130221500_renewal_reminders_14_day.sql.
-- Restores the live check (45_day, 30_day, 2_day only). Do not run if any 14_day rows already exist;
-- the restored check would fail. This revert does not delete rows.

alter table public.renewal_reminders
  drop constraint renewal_reminders_reminder_type_check;

alter table public.renewal_reminders
  add constraint renewal_reminders_reminder_type_check
  check (reminder_type = any (array['45_day'::text, '30_day'::text, '2_day'::text]));
