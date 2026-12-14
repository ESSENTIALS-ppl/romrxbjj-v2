-- Revert. Fails if any 'survey' rows exist; move or delete them first.
begin;
alter table public.client_feedback drop constraint client_feedback_category_check;
alter table public.client_feedback add constraint client_feedback_category_check
  check (category = any (array['bug'::text, 'feature'::text, 'general'::text]));
commit;
