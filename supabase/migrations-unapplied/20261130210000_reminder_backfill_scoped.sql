-- A (Jim, Mon Nov 30 2026 3:09 PM ET: "Yes to a and b but I need to see the email drafts before any go out"). BUILD ONLY. NOT APPLIED.
-- Apply ONLY via MCP apply_migration (name: reminder_backfill_scoped_20261130), in the same release as B, after Jim's final yes.
-- Rollback: 20261130210000_reminder_backfill_scoped.rollback.sql.
--
-- Scope: treat the default-on toggles as opt-in for the RETEST and LAPSED emails ONLY (and the B catch-ups that ride on them).
-- It does NOT touch retest_opt_in_at / protocol_opt_in_at / digest_opt_in_at. Those also gate the daily protocol-day email,
-- check7/check14 and the rombot-checkin day-3 email; backfilling them would start those for real users too.
-- Instead it writes two NEW markers that only lifecycle-emails B code reads (logic.ts BACKFILL):
--   retest_backfill_at  -> retest, retest_overdue      lapsed_backfill_at -> lapsed, long_lapsed
-- With the live v14 code these columns are ignored (no email changes until the B code is deployed).
-- Real users only: same test rule as AUTO-EMAILS-PROOF-20261130 (ccc7b966). updated_at is preserved (trigger paused for the write).

-- 1) backup of exactly which rows this migration marks (service role only)
create table if not exists public.reminder_backfill_20261130_backup (
  user_id uuid primary key,
  pref_id uuid not null,
  updated_at_before timestamptz not null,
  set_retest boolean not null,
  set_lapsed boolean not null,
  backed_up_at timestamptz not null default now()
);
alter table public.reminder_backfill_20261130_backup enable row level security;
revoke all on table public.reminder_backfill_20261130_backup from public, anon, authenticated;

-- 2) the two scoped markers
alter table public.notification_preferences add column if not exists retest_backfill_at timestamptz;
alter table public.notification_preferences add column if not exists lapsed_backfill_at timestamptz;
comment on column public.notification_preferences.retest_backfill_at is
  'A backfill 2026-11-30: counts as opt-in ONLY for the retest and retest_overdue emails. Cleared when Retest reminders goes off.';
comment on column public.notification_preferences.lapsed_backfill_at is
  'A backfill 2026-11-30: counts as opt-in ONLY for the lapsed and long_lapsed emails. Cleared when Plan day reminders goes off.';

-- 3) guard: clients can never write the new markers, and turning a toggle off clears its marker (same as the opt-in markers)
create or replace function public.notif_opt_in_guard()
 returns trigger
 language plpgsql
 set search_path to 'public'
as $function$
begin
  if current_user in ('anon', 'authenticated') then
    if tg_op = 'INSERT' then
      new.retest_opt_in_at := null; new.protocol_opt_in_at := null; new.digest_opt_in_at := null;
      new.retest_backfill_at := null; new.lapsed_backfill_at := null;
    else
      new.retest_opt_in_at := old.retest_opt_in_at; new.protocol_opt_in_at := old.protocol_opt_in_at; new.digest_opt_in_at := old.digest_opt_in_at;
      new.retest_backfill_at := old.retest_backfill_at; new.lapsed_backfill_at := old.lapsed_backfill_at;
    end if;
  end if;
  if new.retest_reminders   is not true then new.retest_opt_in_at   := null; new.retest_backfill_at := null; end if;
  if new.email_reminders    is not true then new.protocol_opt_in_at := null; new.lapsed_backfill_at := null; end if;
  if new.weekly_digest      is not true then new.digest_opt_in_at   := null; end if;
  return new;
end $function$;

-- 4) pick the rows: real users, toggle on, no explicit marker yet
with real as (
  select u.id
  from public.users u
  join auth.users au on au.id = u.id
  where au.deleted_at is null
    and coalesce(btrim(u.email), '') <> ''
    and not coalesce(public.is_test_account(u.email), false)
    and coalesce(au.raw_app_meta_data ->> 'test_fixture', '') <> 'true'
    and left(u.id::text, 8) not in ('7c71e421', '076ce453', 'ebfe4f3d')
    and u.email not ilike '%example.com' and u.email not ilike 'jim%' and u.email not ilike '%@romrx.io' and u.email not ilike '%+%'
    -- the 6 never-unlocked (U3) accounts, by full id: 4 Sep 21 bulk-import rows + 2 others (Jim 5:07 / 5:08 PM ET via Grant). Rows untouched.
    and u.id not in ('48a9640d-bb65-4043-9001-291c5bcf728f'::uuid, 'd637d856-98ec-428a-a167-08bcdabfcf48'::uuid, '79c4cf6a-d09e-4803-8c8f-694859f8e27d'::uuid, '569ac141-cd8a-4bb8-a422-5aa148439928'::uuid, '76763565-f249-466d-aac6-4e42bfe836ef'::uuid, 'a1d7509e-93e7-4a9d-a843-506a897b645d'::uuid)
)
insert into public.reminder_backfill_20261130_backup (user_id, pref_id, updated_at_before, set_retest, set_lapsed)
select p.user_id, p.id, p.updated_at,
       (p.retest_reminders is true and p.retest_opt_in_at is null),
       (p.email_reminders is true and p.protocol_opt_in_at is null)
from public.notification_preferences p
join real r on r.id = p.user_id
where (p.retest_reminders is true and p.retest_opt_in_at is null)
   or (p.email_reminders is true and p.protocol_opt_in_at is null)
on conflict (user_id) do nothing;

-- 5) safety stop: the Nov 30 count was 16 rows (16 retest, 13 lapsed). Abort the whole migration if it is far off.
--    With the 6 U3 ids excluded (Jim 5:08 PM ET) the Nov 30 preview is 10 rows (10 retest, 9 lapsed).
do $$
declare n int; begin
  select count(*) into n from public.reminder_backfill_20261130_backup;
  if n > 25 then raise exception 'reminder backfill: % rows selected, expected about 16; aborting', n; end if;
  raise notice 'reminder backfill: % rows', n;
end $$;

-- 6) write the markers without bumping updated_at
alter table public.notification_preferences disable trigger notif_updated_at;
update public.notification_preferences p
   set retest_backfill_at = case when b.set_retest then now() else p.retest_backfill_at end,
       lapsed_backfill_at = case when b.set_lapsed then now() else p.lapsed_backfill_at end
  from public.reminder_backfill_20261130_backup b
 where b.pref_id = p.id;
alter table public.notification_preferences enable trigger notif_updated_at;
