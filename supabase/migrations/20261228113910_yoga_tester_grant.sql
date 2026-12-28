-- 01-yoga-tester-grant.STAGED.sql  (v2, Jim Decision 4)
-- ROMRx +Yoga. STAGED ONLY. NOT APPLIED. Needs Jim's explicit yes before any apply.
-- Apply path when approved: Supabase MCP apply_migration only, never CLI db push.
--
-- Jim Decision 4 (locked 2026-12-28): open the noindex ROMRx +Yoga preview to any signed-in
-- Base account (including QA ebfe4f3d), and hide the public romrxyoga.com preview links on
-- romrx.io until public launch. Hiding those links is frontend work, not this SQL.
-- This file replaces the v1 version, which only granted EXECUTE and kept the tester allowlist.
--
-- Problem (read-only audit 2026-12-27 11:27 PM ET):
--   Live romrxyoga.com has VITE_YOGA_TESTER_ONLY=true. The signed-in browser calls
--   supabase.rpc('is_yoga_tester'). EXECUTE on public.is_yoga_tester() is false for
--   anon and false for authenticated, true for service_role only.
--
-- Live definition (read-only, 2026-12-28 ET):
--   CREATE OR REPLACE FUNCTION public.is_yoga_tester()
--    RETURNS boolean
--    LANGUAGE sql
--    STABLE SECURITY DEFINER
--    SET search_path TO 'public'
--   AS $function$
--     select exists (select 1 from public.yoga_testers where email = lower(coalesce(auth.jwt() ->> 'email','')));
--   $function$
--
-- Change: same signature, same return type, same STABLE SECURITY DEFINER and search_path.
-- Returns true when the caller is signed in AND
--   (a) the caller's public.users row has base_status = 'active' (QA ebfe4f3d is active), OR
--   (b) the caller's email is still on the public.yoga_testers allowlist.
-- A signed-out caller (no auth.uid()) gets false. anon gets no EXECUTE.
--
-- PRECONDITION (read-only):
--   select has_function_privilege('authenticated', 'public.is_yoga_tester()', 'EXECUTE') as authenticated,
--          has_function_privilege('anon', 'public.is_yoga_tester()', 'EXECUTE') as anon;  -- expect false, false
--   select pg_get_functiondef('public.is_yoga_tester()'::regprocedure);

CREATE OR REPLACE FUNCTION public.is_yoga_tester()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select auth.uid() is not null and (
    exists (
      select 1 from public.users u
      where u.id = auth.uid() and u.base_status = 'active'
    )
    or exists (
      select 1 from public.yoga_testers t
      where t.email = lower(coalesce(auth.jwt() ->> 'email', ''))
    )
  );
$function$;

-- Idempotent: GRANT on an already granted function is a no-op.
GRANT EXECUTE ON FUNCTION public.is_yoga_tester() TO authenticated;

-- Keep anon out (idempotent; already revoked today).
REVOKE EXECUTE ON FUNCTION public.is_yoga_tester() FROM anon;
REVOKE EXECUTE ON FUNCTION public.is_yoga_tester() FROM PUBLIC;

-- VERIFICATION (read-only):
--   select has_function_privilege('authenticated', 'public.is_yoga_tester()', 'EXECUTE') as authenticated,
--          has_function_privilege('anon', 'public.is_yoga_tester()', 'EXECUTE') as anon,
--          has_function_privilege('service_role', 'public.is_yoga_tester()', 'EXECUTE') as service_role;
--   -- expect authenticated = true, anon = false, service_role = true
--   select prosecdef, provolatile from pg_proc where oid = 'public.is_yoga_tester()'::regprocedure;
--   -- expect prosecdef = true, provolatile = 's'
--   Allowlist row count unchanged (expect 3):
--   select count(*) from public.yoga_testers;
--
-- ROLLBACK (restore the live definition above, then remove the grant):
--   CREATE OR REPLACE FUNCTION public.is_yoga_tester()
--    RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path TO 'public'
--   AS $function$
--     select exists (select 1 from public.yoga_testers where email = lower(coalesce(auth.jwt() ->> 'email','')));
--   $function$;
--   REVOKE EXECUTE ON FUNCTION public.is_yoga_tester() FROM authenticated;
