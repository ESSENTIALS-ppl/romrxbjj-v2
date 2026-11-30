-- Rollback for 20261130_updates_opt_out.sql. Apply ONLY via MCP apply_migration.
-- Order: first put unsubscribe back on v22 code and roll back 20261130200100_features_update_email (it reads the column).
-- Dropping the column discards recorded update-email opt-outs; count first: select count(*) from public.users where updates_opt_out;
drop view if exists public.profiles;
create view public.profiles with (security_invoker = true) as
  select id, email, full_name, marketing_opt_out, base_status, active_sport, created_at
  from public.users;
-- DROP VIEW loses grants: restore the live set read Nov 30 2026 (ALL to anon, authenticated, service_role; owner postgres). No dependents.
grant all on public.profiles to anon, authenticated, service_role;
alter table public.users drop column if exists updates_opt_out;
