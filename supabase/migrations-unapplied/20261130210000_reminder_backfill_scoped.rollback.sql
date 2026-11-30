-- Rollback for 20261130210000_reminder_backfill_scoped.sql. Apply ONLY via MCP apply_migration (name: reminder_backfill_scoped_20261130_rollback).
-- Run AFTER lifecycle-emails is back on v14 (ezbr 77358262), or with RETEST_OVERDUE_SEND / LONG_LAPSED_SEND off, so nothing reads the markers.
-- Restores the exact pre-state: the two marker columns did not exist, the guard function is restored byte-for-byte from prod (read 2026-11-30),
-- and updated_at was never changed by the forward migration (trigger paused). The backup table is kept as history; drop it only with Jim's yes.
-- Before running, record what is being undone (counts only):
--   select count(*) filter (where set_retest), count(*) filter (where set_lapsed) from public.reminder_backfill_20261130_backup;

create or replace function public.notif_opt_in_guard()
 returns trigger
 language plpgsql
 set search_path to 'public'
as $function$
begin
  if current_user in ('anon', 'authenticated') then
    if tg_op = 'INSERT' then
      new.retest_opt_in_at := null; new.protocol_opt_in_at := null; new.digest_opt_in_at := null;
    else
      new.retest_opt_in_at := old.retest_opt_in_at; new.protocol_opt_in_at := old.protocol_opt_in_at; new.digest_opt_in_at := old.digest_opt_in_at;
    end if;
  end if;
  if new.retest_reminders   is not true then new.retest_opt_in_at   := null; end if;
  if new.email_reminders    is not true then new.protocol_opt_in_at := null; end if;
  if new.weekly_digest      is not true then new.digest_opt_in_at   := null; end if;
  return new;
end $function$;

alter table public.notification_preferences drop column if exists retest_backfill_at;
alter table public.notification_preferences drop column if exists lapsed_backfill_at;
-- Kept on purpose (no delete without Jim's yes): public.reminder_backfill_20261130_backup.
