-- Decision 2 Approved (Jim Scott, Dec 27, 2026, 9:49 PM ET, Sable transcript t4467u)
-- 1. Allow 'UNRATED' in public.technique_eligibility.tier CHECK constraint.
-- 2. Update public.recompute_user_eligibility(uuid) so:
--    - req_count = 0 (e.g. 91 all-null +BB isolation lifts) -> 'GREEN' (Ready)
--    - measured_count < req_count (any skipped required joint) -> 'UNRATED' (never GREEN/Ready)

ALTER TABLE public.technique_eligibility
  DROP CONSTRAINT IF EXISTS technique_eligibility_tier_check;

ALTER TABLE public.technique_eligibility
  ADD CONSTRAINT technique_eligibility_tier_check
  CHECK (tier = ANY (ARRAY['GREEN'::text, 'YELLOW'::text, 'RED'::text, 'UNRATED'::text]));

CREATE OR REPLACE FUNCTION public.recompute_user_eligibility(p_user_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_assessment   assessments%ROWTYPE;
  v_sports       text[];
  v_sport        text;
  v_now          timestamptz := now();
  v_result       jsonb := '{}'::jsonb;
  v_written      int;
  v_has_any      boolean := false;
BEGIN
  SELECT array_remove(COALESCE(sports_enabled, ARRAY['general']::text[]), 'general')
    INTO v_sports
    FROM users WHERE id = p_user_id;

  IF v_sports IS NULL OR array_length(v_sports, 1) IS NULL THEN
    RETURN jsonb_build_object('user_id', p_user_id, 'status', 'no_owned_sports');
  END IF;

  SELECT * INTO v_assessment
    FROM assessments
   WHERE user_id = p_user_id
     AND check_kind IS DISTINCT FROM 'quick'
   ORDER BY assessed_at DESC NULLS LAST, created_at DESC NULLS LAST
   LIMIT 1;

  IF v_assessment.id IS NULL THEN
    RETURN jsonb_build_object('user_id', p_user_id, 'status', 'no_assessment');
  END IF;

  -- Decision 8 skip-all guard: require at least one measured evaluable joint.
  v_has_any := (
    v_assessment.hip_er_l IS NOT NULL OR v_assessment.hip_er_r IS NOT NULL OR
    v_assessment.hip_ir_l IS NOT NULL OR v_assessment.hip_ir_r IS NOT NULL OR
    v_assessment.hip_abd_l IS NOT NULL OR v_assessment.hip_abd_r IS NOT NULL OR
    v_assessment.hip_flex_l IS NOT NULL OR v_assessment.hip_flex_r IS NOT NULL OR
    v_assessment.shoulder_er_l IS NOT NULL OR v_assessment.shoulder_er_r IS NOT NULL OR
    v_assessment.shoulder_flex_l IS NOT NULL OR v_assessment.shoulder_flex_r IS NOT NULL OR
    v_assessment.ankle_df_l IS NOT NULL OR v_assessment.ankle_df_r IS NOT NULL OR
    v_assessment.cervical_rot_l IS NOT NULL OR v_assessment.cervical_rot_r IS NOT NULL OR
    v_assessment.cervical_lat_l IS NOT NULL OR v_assessment.cervical_lat_r IS NOT NULL OR
    v_assessment.lumbar_flex IS NOT NULL OR
    v_assessment.lumbar_ext IS NOT NULL OR
    v_assessment.cervical_flex IS NOT NULL OR
    v_assessment.cervical_ext IS NOT NULL
  );

  IF NOT v_has_any THEN
    RETURN jsonb_build_object(
      'user_id', p_user_id,
      'assessment_id', v_assessment.id,
      'status', 'no_measurements'
    );
  END IF;

  BEGIN
    PERFORM public.compute_joint_scores(v_assessment.id);
  EXCEPTION WHEN OTHERS THEN
    NULL;
  END;

  FOREACH v_sport IN ARRAY v_sports LOOP
    IF v_sport NOT IN ('bjj', 'bodybuilding') THEN
      v_result := v_result || jsonb_build_object(v_sport, 'skipped_no_catalog');
      CONTINUE;
    END IF;

    WITH
    av AS (
      SELECT
        LEAST(v_assessment.hip_er_l,        v_assessment.hip_er_r)        AS hip_er,
        LEAST(v_assessment.hip_ir_l,        v_assessment.hip_ir_r)        AS hip_ir,
        LEAST(v_assessment.hip_abd_l,       v_assessment.hip_abd_r)       AS hip_abd,
        LEAST(v_assessment.hip_flex_l,      v_assessment.hip_flex_r)      AS hip_flex,
        LEAST(v_assessment.shoulder_er_l,   v_assessment.shoulder_er_r)   AS shoulder_er,
        LEAST(v_assessment.shoulder_flex_l, v_assessment.shoulder_flex_r) AS shoulder_flex,
        LEAST(v_assessment.ankle_df_l,      v_assessment.ankle_df_r)      AS ankle_df,
        LEAST(v_assessment.cervical_rot_l,  v_assessment.cervical_rot_r)  AS cervical_rot,
        LEAST(v_assessment.cervical_lat_l,  v_assessment.cervical_lat_r)  AS cervical_lat,
        v_assessment.lumbar_flex   AS lumbar_flex,
        v_assessment.lumbar_ext    AS lumbar_ext,
        v_assessment.cervical_flex AS cervical_flex,
        v_assessment.cervical_ext  AS cervical_ext
    ),
    reqs AS (
      SELECT t.id AS technique_id, t.code AS technique_code,
             j.joint, j.thresh, j.aval
      FROM techniques t
      CROSS JOIN LATERAL (
        VALUES
          ('hip_er',        t.hip_er_min,        (SELECT hip_er FROM av)),
          ('hip_ir',        t.hip_ir_min,        (SELECT hip_ir FROM av)),
          ('hip_abd',       t.hip_abd_min,       (SELECT hip_abd FROM av)),
          ('hip_flex',      t.hip_flex_min,      (SELECT hip_flex FROM av)),
          ('shoulder_er',   t.shoulder_er_min,   (SELECT shoulder_er FROM av)),
          ('shoulder_flex', t.shoulder_flex_min, (SELECT shoulder_flex FROM av)),
          ('ankle_df',      t.ankle_df_min,      (SELECT ankle_df FROM av)),
          ('cervical_rot',  t.cervical_rot_min,  (SELECT cervical_rot FROM av)),
          ('cervical_lat',  t.cervical_lat_min,  (SELECT cervical_lat FROM av)),
          ('lumbar_flex',   t.lumbar_flex_min,   (SELECT lumbar_flex FROM av)),
          ('lumbar_ext',    t.lumbar_ext_min,    (SELECT lumbar_ext FROM av)),
          ('cervical_flex', t.cervical_flex_min, (SELECT cervical_flex FROM av)),
          ('cervical_ext',  t.cervical_ext_min,  (SELECT cervical_ext FROM av))
      ) AS j(joint, thresh, aval)
      WHERE t.sport = v_sport
        AND NOT EXISTS (SELECT 1 FROM public.technique_eligibility_exclusions x WHERE x.technique_id = t.id)
        AND j.thresh IS NOT NULL AND j.thresh <> 0
    ),
    per_tech AS (
      SELECT
        t.id AS technique_id, t.code AS technique_code,
        MIN(CASE WHEN r.aval IS NOT NULL THEN r.aval / r.thresh END) AS worst_ratio,
        COUNT(r.joint) AS req_count,
        COUNT(r.aval) AS measured_count,
        ARRAY_REMOVE(ARRAY_AGG(
          CASE WHEN r.aval IS NOT NULL AND r.aval / r.thresh < 0.90
               THEN r.joint || ':' || fmt_num(r.aval) || ' vs min ' || fmt_num(r.thresh) END
        ), NULL) AS below_band,
        ARRAY_REMOVE(ARRAY_AGG(
          CASE WHEN r.aval IS NOT NULL AND r.aval / r.thresh >= 0.90 AND r.aval / r.thresh < 1.0
               THEN r.joint || ':' || fmt_num(r.aval) || ' vs min ' || fmt_num(r.thresh) END
        ), NULL) AS band,
        ARRAY_REMOVE(ARRAY_AGG(
          CASE WHEN r.aval IS NULL
               THEN r.joint || ':not_measured(min ' || fmt_num(r.thresh) || ')' END
        ), NULL) AS missing
      FROM techniques t
      LEFT JOIN reqs r ON r.technique_id = t.id
      WHERE t.sport = v_sport
        AND NOT EXISTS (SELECT 1 FROM public.technique_eligibility_exclusions x WHERE x.technique_id = t.id)
      GROUP BY t.id, t.code
    ),
    classified AS (
      SELECT
        technique_id, technique_code,
        CASE
          WHEN req_count = 0 THEN 'GREEN'
          WHEN measured_count < req_count THEN 'UNRATED'
          WHEN worst_ratio < 0.90 THEN 'RED'
          WHEN worst_ratio < 1.0 THEN 'YELLOW'
          ELSE 'GREEN'
        END AS tier,
        CASE
          WHEN req_count = 0 THEN ARRAY[]::text[]
          WHEN measured_count < req_count THEN COALESCE(missing, ARRAY[]::text[])
          WHEN worst_ratio < 0.90 THEN COALESCE(below_band, ARRAY[]::text[])
          WHEN worst_ratio < 1.0 THEN COALESCE(band, ARRAY[]::text[])
          ELSE ARRAY[]::text[]
        END AS limiting_joints
      FROM per_tech
    )
    INSERT INTO technique_eligibility
      (user_id, athlete_id, assessment_id, technique_id, technique_code, sport, tier, limiting_joints, computed_at)
    SELECT
      p_user_id, v_assessment.athlete_id, v_assessment.id, c.technique_id, c.technique_code,
      v_sport, c.tier, c.limiting_joints, v_now
    FROM classified c
    ON CONFLICT (user_id, assessment_id, technique_id)
    DO UPDATE SET
      tier = EXCLUDED.tier,
      limiting_joints = EXCLUDED.limiting_joints,
      technique_code = EXCLUDED.technique_code,
      sport = EXCLUDED.sport,
      athlete_id = EXCLUDED.athlete_id,
      computed_at = EXCLUDED.computed_at;

    GET DIAGNOSTICS v_written = ROW_COUNT;
    v_result := v_result || jsonb_build_object(v_sport, v_written);
  END LOOP;

  RETURN jsonb_build_object(
    'user_id', p_user_id,
    'assessment_id', v_assessment.id,
    'status', 'ok',
    'written', v_result
  );
END;
$function$
;
