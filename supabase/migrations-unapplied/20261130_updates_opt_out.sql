-- 20261130_updates_opt_out (shared contract, Nov 30 2026). BUILD ONLY. NOT APPLIED.
-- Apply ONLY via MCP apply_migration, and only after Jim's own yes. Rollback: 20261130_updates_opt_out.rollback.sql.
-- updates_opt_out = product update emails only (features update email, reminder catch-up emails). Set by unsubscribe scope "updates".
-- It never changes marketing_opt_out or any reminder toggle. No column UPDATE grant to anon or authenticated, so only the service role writes it.
-- public.profiles is a view over public.users (security_invoker=true); it is re-created with the same 7 columns in the same order plus
-- updates_opt_out at the end (CREATE OR REPLACE VIEW keeps its grants and options).

alter table public.users add column if not exists updates_opt_out boolean not null default false;
comment on column public.users.updates_opt_out is
  'Product update emails only. Set by unsubscribe token scope "updates". Never affects marketing_opt_out or reminder toggles.';

create or replace view public.profiles with (security_invoker = true) as
  select id, email, full_name, marketing_opt_out, base_status, active_sport, created_at, updates_opt_out
  from public.users;
