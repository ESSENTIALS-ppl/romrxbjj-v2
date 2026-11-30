-- 20261130200100_features_update_email (Jim, Nov 30 2026 2:52 PM ET: draft only). BUILD ONLY. NOT APPLIED.
-- Requires 20261130_updates_opt_out first (users.updates_opt_out). Apply ONLY via MCP apply_migration after Jim's own yes.
-- Rollback: 20261130200100_features_update_email.rollback.sql.
-- 1) public.features_update_recipients(): the one eligibility filter the features-update-email sender reads (service_role only).
-- 2) public.features_update_call(p_send): posts to the sender with the vault cron secret, the same way public.cron_call_edge does.
--    p_send false (default) = dry run body {}. p_send true adds {"send":"features_update_20261130"}; the function still sends only
--    if FEATURES_UPDATE_SEND is exactly "on" and its copy is marked ready.

create or replace function public.features_update_recipients()
returns table (user_id uuid, email text, full_name text, marketing_opt_out boolean, updates_opt_out boolean, variant text)
language sql
stable
security definer
set search_path to 'pg_catalog', 'public', 'ops', 'auth', 'pg_temp'
as $$
  -- variant (Kai v4 groups): U1 legacy free beta (grandfathered_at set); U2 Base with a card (Base Stripe subscription, active);
  -- U3 signed up, never unlocked Base (base_status inactive). Anything else returns null and the sender skips it (no_variant).
  select u.id, u.email, u.full_name, coalesce(u.marketing_opt_out, false), coalesce(u.updates_opt_out, false),
         case when u.grandfathered_at is not null then 'U1'
              when u.base_stripe_subscription_id is not null and u.base_status = 'active' then 'U2'
              -- U3 (never unlocked Base, base_status inactive) is CANCELLED (Jim 5:08 PM ET via Grant): no U3 rows, ever.
         end
  from public.users u
  join auth.users au on au.id = u.id
  where coalesce(btrim(u.email), '') <> ''
    and coalesce(u.marketing_opt_out, false) = false
    and coalesce(u.updates_opt_out, false) = false
    and au.deleted_at is null
    and coalesce(au.raw_app_meta_data ->> 'test_fixture', '') <> 'true'
    and not public.is_test_account(u.email)
    and not ops.is_excluded_from_metrics(u.id)
    and left(u.id::text, 8) not in ('7c71e421', '076ce453', 'ebfe4f3d')
    and u.id <> 'e60cdb1c-c0e2-4e0d-809e-adcafe6facfd'::uuid  -- smoke-test account, no test flag on the row (Grant 4:19 PM ET)
    -- the four Sep 21 bulk-import rows, not real users (Jim 5:07 PM ET via Grant)
    and u.id not in ('48a9640d-bb65-4043-9001-291c5bcf728f'::uuid, 'd637d856-98ec-428a-a167-08bcdabfcf48'::uuid, '79c4cf6a-d09e-4803-8c8f-694859f8e27d'::uuid, '569ac141-cd8a-4bb8-a422-5aa148439928'::uuid)
    and not exists (select 1 from public.account_deletion_requests r
                    where r.user_id = u.id and r.status in ('requested', 'in_progress'))
    and not exists (select 1 from public.client_feedback f
                    where f.user_id = u.id and f.metadata ->> 'kind' = 'account_deletion_request')
  order by u.created_at
$$;
revoke all on function public.features_update_recipients() from public, anon, authenticated;
grant execute on function public.features_update_recipients() to service_role;

create or replace function public.features_update_call(p_send boolean default false)
returns bigint
language plpgsql
security definer
set search_path to ''
as $$
declare
  v_secret text;
begin
  select ds.decrypted_secret into v_secret from vault.decrypted_secrets ds where ds.name = 'cron_webhook_secret';
  return net.http_post(
    url := 'https://cqzvqzwwevnflinxgnpp.supabase.co/functions/v1/features-update-email',
    body := case when p_send then jsonb_build_object('send', 'features_update_20261130') else '{}'::jsonb end,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-secret', coalesce(v_secret, '')),
    timeout_milliseconds := 120000
  );
end;
$$;
revoke all on function public.features_update_call(boolean) from public, anon, authenticated, service_role;
