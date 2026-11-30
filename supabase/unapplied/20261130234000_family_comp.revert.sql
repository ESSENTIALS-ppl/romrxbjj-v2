-- UNAPPLIED revert. Use only after 20261130234000_family_comp.sql was applied, and only with Jim's yes.
-- Drops the guard, helper, and table (including any grants). Does not change public.users rows.
-- Anyone who was on a grant would still show as active until a separate, reviewed status update.

DROP TRIGGER IF EXISTS family_comp_guard_users ON public.users;
DROP FUNCTION IF EXISTS public.family_comp_guard_users();
DROP FUNCTION IF EXISTS public.is_family_comp(uuid);
DROP TABLE IF EXISTS public.family_comp;
