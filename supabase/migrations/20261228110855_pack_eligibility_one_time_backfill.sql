-- STAGED ONLY. NOT APPLIED. Read-only preview first; the DO block is a prod write if run.
-- One-time backfill for any account that already has an active pack but 0 eligibility rows
-- for that pack, even though it has a full assessment.
-- As of Dec 27 2026 about 11:40 PM ET the preview returns 0 rows (see findings), so this is
-- only a safety net for grants made before the trigger in 01 is installed.
-- Protected accounts are excluded and must never be touched:
--   7c71e421, 076ce453, c414e503, 3a024218 (matched by id prefix).

-- Preview (read-only):
SELECT left(se.user_id::text, 8) AS uid_prefix, se.sport,
       (se.sport = ANY (COALESCE(u.sports_enabled, '{}'))) AS in_sports_enabled
  FROM public.sport_entitlements se
  JOIN public.users u ON u.id = se.user_id
 WHERE se.status = 'active'
   AND se.sport IN ('bjj', 'bodybuilding')
   AND (se.expires_at IS NULL OR se.expires_at > now())
   AND left(se.user_id::text, 8) NOT IN ('7c71e421', '076ce453', 'c414e503', '3a024218')
   AND EXISTS (SELECT 1 FROM public.assessments a
                WHERE a.user_id = se.user_id AND a.check_kind IS DISTINCT FROM 'quick')
   AND NOT EXISTS (SELECT 1 FROM public.technique_eligibility te
                    WHERE te.user_id = se.user_id AND te.sport = se.sport);

-- Apply (only with Jim's go-ahead), same logic as the trigger:
-- DO $do$
-- DECLARE r record;
-- BEGIN
--   FOR r IN
--     SELECT se.user_id, se.sport
--       FROM public.sport_entitlements se
--      WHERE se.status = 'active'
--        AND se.sport IN ('bjj', 'bodybuilding')
--        AND (se.expires_at IS NULL OR se.expires_at > now())
--        AND left(se.user_id::text, 8) NOT IN ('7c71e421', '076ce453', 'c414e503', '3a024218')
--        AND EXISTS (SELECT 1 FROM public.assessments a
--                     WHERE a.user_id = se.user_id AND a.check_kind IS DISTINCT FROM 'quick')
--        AND NOT EXISTS (SELECT 1 FROM public.technique_eligibility te
--                         WHERE te.user_id = se.user_id AND te.sport = se.sport)
--   LOOP
--     PERFORM public.add_sport_access(r.user_id, r.sport);
--   END LOOP;
-- END
-- $do$;
