-- 03-yoga-saved-flows.STAGED.sql  (Jim Decision 5)
-- ROMRx +Yoga. STAGED ONLY. NOT APPLIED. Needs Jim's explicit yes before any apply.
-- Apply path when approved: Supabase MCP apply_migration only, never CLI db push.
--
-- Jim Decision 5 (locked 2026-12-28): sync saved yoga flows across devices in Supabase before launch.
--
-- Frontend shape (read-only, Jules worktree /workspace/worktrees/yoga-obvious-20261227, src/lib/flowStore.ts):
--   localStorage key yoga_flows_v3:<userId>, legacy single flow yoga_flow_v2.
--   SavedFlow = { id: string, name: string, entries: FlowEntry[], updatedAt: string, restSec?: number }
--   FlowEntry = { code: string, side: 'L' | 'R' | null, hold?: number }
--   Limits: MAX_FLOWS 40, MAX_ENTRIES 80. A blank name becomes "My flow".
--   Client ids look like "u-<base36 time>-<rand>", not uuids, so they are kept in client_id.
--
-- poses jsonb holds the entries array as is: [{"code":"SUN03","side":null,"hold":30}, ...]
-- rest_sec and client_id are two extra nullable columns so nothing in SavedFlow is lost.
--
-- PRECONDITION (read-only):
--   select to_regclass('public.yoga_saved_flows');  -- expect NULL (table does not exist, checked 2026-12-28 ET)
--   select proname from pg_proc where proname = 'set_updated_at';  -- expect 1 row (existing helper reused)

BEGIN;

CREATE TABLE IF NOT EXISTS public.yoga_saved_flows (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  client_id text,
  name text NOT NULL,
  poses jsonb NOT NULL DEFAULT '[]'::jsonb,
  rest_sec integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT yoga_saved_flows_name_chk
    CHECK (char_length(btrim(name)) BETWEEN 1 AND 80),
  CONSTRAINT yoga_saved_flows_poses_array_chk
    CHECK (jsonb_typeof(poses) = 'array'),
  CONSTRAINT yoga_saved_flows_poses_len_chk
    CHECK (jsonb_array_length(poses) <= 80),
  CONSTRAINT yoga_saved_flows_rest_sec_chk
    CHECK (rest_sec IS NULL OR rest_sec BETWEEN 0 AND 600),
  CONSTRAINT yoga_saved_flows_client_id_chk
    CHECK (client_id IS NULL OR char_length(client_id) BETWEEN 1 AND 64)
);

-- One server row per client flow id, per user. Lets the frontend upsert by its own id.
CREATE UNIQUE INDEX IF NOT EXISTS yoga_saved_flows_user_client_id_key
  ON public.yoga_saved_flows (user_id, client_id)
  WHERE client_id IS NOT NULL;

-- Fast per-user listing, newest first.
CREATE INDEX IF NOT EXISTS yoga_saved_flows_user_updated_idx
  ON public.yoga_saved_flows (user_id, updated_at DESC);

-- Reuse the existing helper public.set_updated_at() (sets new.updated_at = now()).
DROP TRIGGER IF EXISTS yoga_saved_flows_set_updated_at ON public.yoga_saved_flows;
CREATE TRIGGER yoga_saved_flows_set_updated_at
  BEFORE UPDATE ON public.yoga_saved_flows
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.yoga_saved_flows ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS yoga_saved_flows_select_own ON public.yoga_saved_flows;
CREATE POLICY yoga_saved_flows_select_own ON public.yoga_saved_flows
  FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS yoga_saved_flows_insert_own ON public.yoga_saved_flows;
CREATE POLICY yoga_saved_flows_insert_own ON public.yoga_saved_flows
  FOR INSERT TO authenticated
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS yoga_saved_flows_update_own ON public.yoga_saved_flows;
CREATE POLICY yoga_saved_flows_update_own ON public.yoga_saved_flows
  FOR UPDATE TO authenticated
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS yoga_saved_flows_delete_own ON public.yoga_saved_flows;
CREATE POLICY yoga_saved_flows_delete_own ON public.yoga_saved_flows
  FOR DELETE TO authenticated
  USING ((select auth.uid()) = user_id);

REVOKE ALL ON public.yoga_saved_flows FROM anon;
REVOKE ALL ON public.yoga_saved_flows FROM PUBLIC;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.yoga_saved_flows TO authenticated;

COMMIT;

-- VERIFICATION (read-only):
--   select column_name, data_type, is_nullable, column_default
--   from information_schema.columns where table_schema = 'public' and table_name = 'yoga_saved_flows'
--   order by ordinal_position;
--   select relrowsecurity from pg_class where oid = 'public.yoga_saved_flows'::regclass;  -- expect true
--   select policyname, cmd, roles, qual, with_check from pg_policies
--   where schemaname = 'public' and tablename = 'yoga_saved_flows';  -- expect 4 policies, authenticated only
--   select grantee, privilege_type from information_schema.role_table_grants
--   where table_schema = 'public' and table_name = 'yoga_saved_flows' order by 1, 2;  -- anon: none
--   select tgname from pg_trigger where tgrelid = 'public.yoga_saved_flows'::regclass and not tgisinternal;
--
-- ROLLBACK:
--   DROP TABLE IF EXISTS public.yoga_saved_flows;
