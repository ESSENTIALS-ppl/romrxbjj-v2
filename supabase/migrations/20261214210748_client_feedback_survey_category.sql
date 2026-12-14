-- APPLIED Dec 14 2026 4:07:48 PM ET via MCP apply_migration as 20261214210748 (Jim yes 4:03 PM ET Dec 14). Pending name was 20261025000000.
-- Survey card B writes client_feedback rows with category survey. Applied body is the two alter statements below (the MCP call ran them without begin/commit).
begin;
alter table public.client_feedback drop constraint client_feedback_category_check;
alter table public.client_feedback add constraint client_feedback_category_check
  check (category = any (array['bug'::text, 'feature'::text, 'general'::text, 'survey'::text]));
commit;
