-- Rollback for 20261130200100_features_update_email.sql. Apply ONLY via MCP apply_migration. Run before rolling back 20261130_updates_opt_out.
drop function if exists public.features_update_call(boolean);
drop function if exists public.features_update_recipients();
