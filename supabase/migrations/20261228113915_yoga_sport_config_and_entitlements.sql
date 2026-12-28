-- 02-yoga-sport-config-and-entitlements.STAGED.sql
-- ROMRx +Yoga. STAGED ONLY. NOT APPLIED. Needs Jim's explicit yes before any apply.
-- Apply path when approved: Supabase MCP apply_migration only, never CLI db push.
-- Inserts NO entitlement rows and NO user rows. Grants no account access.
--
-- Live schema read-only, 2026-12-27 ET, project cqzvqzwwevnflinxgnpp:
--   public.sport_config columns:
--     slug text PK, display_name text NOT NULL, short_name text NOT NULL, rank_field text NULL,
--     rank_values text[] NOT NULL default '{}', rank_labels jsonb NOT NULL default '{}',
--     body_label text NOT NULL default 'My Body', game_label text NULL,
--     protocol_label text NOT NULL default 'My Protocol', has_techniques boolean NOT NULL default true,
--     has_schools boolean NOT NULL default false, has_coach_portal boolean NOT NULL default true,
--     theme_accent text NOT NULL default 'teal', is_active boolean NOT NULL default true,
--     sort_order smallint NOT NULL default 100, created_at timestamptz, updated_at timestamptz.
--   Rows today: bjj (sort 10), bodybuilding (sort 20), general (sort 30). No yoga.
--   public.sport_entitlements constraints:
--     sport_entitlements_sport_fkey FOREIGN KEY (sport) REFERENCES sport_config(slug) ON UPDATE CASCADE
--     sport_entitlements_status_check status in (active, past_due, canceled)
--     sport_entitlements_user_id_sport_key UNIQUE (user_id, sport)
--     No CHECK limits sport to bjj / bodybuilding. So the FK is the only thing blocking sport = 'yoga'.
--     Adding the sport_config row is enough for sport_entitlements to accept 'yoga'.
--   public.add_sport_access(uuid, text) and public.remove_sport_access(uuid, text) append or remove
--     p_sport in users.sports_enabled and users.platforms with no sport allowlist. No RPC change needed.
--   Trigger sync_user_sports on users has no sport allowlist. No trigger change needed.
--   users.active_sport references sport_config(slug), so the yoga row also allows active_sport = 'yoga'.
--   public.sport_pack_waitlist:
--     sport_pack_waitlist_site_chk CHECK (site IS NULL OR site = ANY (ARRAY['bjj','bb']))
--     This blocks site = 'yoga' from the staged join-waitlist change, so it is widened below.
--
-- Choices that are NOT product decisions:
--   is_active = false keeps the new row out of any list that filters on is_active until Jim opens +Yoga.
--   game_label NULL, has_techniques false, has_coach_portal false, has_schools false: +Yoga has no
--     technique table rows and no coach or school portal.
--   theme_accent 'slate' copies the neutral 'general' row. Not a brand decision.
--
-- PRECONDITION (read-only):
--   select slug, is_active, sort_order from public.sport_config order by sort_order;  -- expect bjj, bodybuilding, general
--   select pg_get_constraintdef(oid) from pg_constraint where conname = 'sport_pack_waitlist_site_chk';

BEGIN;

INSERT INTO public.sport_config
  (slug, display_name, short_name, rank_field, rank_values, rank_labels,
   body_label, game_label, protocol_label, has_techniques, has_schools, has_coach_portal,
   theme_accent, is_active, sort_order)
VALUES
  ('yoga', 'Yoga', 'YOGA', NULL, ARRAY[]::text[], '{}'::jsonb,
   'My Body', NULL, 'My Protocol', false, false, false,
   'slate', false, 40)
ON CONFLICT (slug) DO NOTHING;

-- Widen the waitlist site check to allow 'yoga'. Existing bjj / bb rows still pass.
ALTER TABLE public.sport_pack_waitlist DROP CONSTRAINT IF EXISTS sport_pack_waitlist_site_chk;
ALTER TABLE public.sport_pack_waitlist
  ADD CONSTRAINT sport_pack_waitlist_site_chk
  CHECK ((site IS NULL) OR (site = ANY (ARRAY['bjj'::text, 'bb'::text, 'yoga'::text])));

COMMIT;

-- VERIFICATION (read-only):
--   select slug, display_name, short_name, is_active, sort_order from public.sport_config where slug = 'yoga';
--   select pg_get_constraintdef(oid) from pg_constraint where conname = 'sport_pack_waitlist_site_chk';
--   Entitlement rows unchanged (expect 0 yoga rows):
--   select count(*) from public.sport_entitlements where sport = 'yoga';
--
-- ROLLBACK (only if no yoga rows exist in any table that references sport_config):
--   ALTER TABLE public.sport_pack_waitlist DROP CONSTRAINT IF EXISTS sport_pack_waitlist_site_chk;
--   ALTER TABLE public.sport_pack_waitlist ADD CONSTRAINT sport_pack_waitlist_site_chk
--     CHECK ((site IS NULL) OR (site = ANY (ARRAY['bjj'::text, 'bb'::text])));
--   DELETE FROM public.sport_config WHERE slug = 'yoga';
