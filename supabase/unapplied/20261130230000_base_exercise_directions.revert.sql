-- Revert for 20261130230000_base_exercise_directions.sql. Restores rombot_context to the live definition read Nov 30 2026 (md5 5d1e048164a311c482a6ba605c023349),
-- drops the Base view and the Base copy table. public.exercises was never changed, so nothing to restore there.
-- v5 (Jim #3, Nov 30 2026 5:13 PM CT): dropping exercise_base_copy also drops the removed_from_base marks, so the 8 low back
-- moves are back to their pre-migration state (shared text, in the library read) after this revert. Nothing else to undo.
create or replace view public.rombot_context with (security_invoker = true) as
 SELECT u.id AS user_id,
    u.full_name,
    u.belt,
    u.platforms,
    u.portal_role,
    u.subscription_status,
    a.id AS latest_assessment_id,
    a.assessed_at,
    a.rom_total,
    a.rom_percentile,
    a.worst_joints,
    a.red_flag_triggered,
    a.red_flag_reasons,
    ( SELECT jsonb_agg(jsonb_build_object('joint', js.joint_key, 'score', js.score, 'left', js.left_value, 'right', js.right_value, 'asymmetry_pct', js.asymmetry_pct, 'flag', js.asymmetry_flag) ORDER BY js.joint_key) AS jsonb_agg
           FROM joint_scores js
          WHERE js.assessment_id = a.id) AS joint_scores,
    ( SELECT jsonb_build_object('green', count(*) FILTER (WHERE te.tier = 'GREEN'::text AND te.flag IS NULL), 'yellow', count(*) FILTER (WHERE te.tier = 'YELLOW'::text AND te.flag IS NULL), 'red', count(*) FILTER (WHERE te.tier = 'RED'::text OR te.flag = 'DELAY_TECHNIQUE'::text)) AS jsonb_build_object
           FROM technique_eligibility te
          WHERE te.user_id = u.id AND te.assessment_id = a.id) AS technique_summary,
    ( SELECT jsonb_agg(jsonb_build_object('name', t.name, 'belt', t.belt, 'category', t.category, 'limiting_joints', te.limiting_joints)) AS jsonb_agg
           FROM technique_eligibility te
             JOIN techniques t ON t.id = te.technique_id
          WHERE te.user_id = u.id AND te.assessment_id = a.id AND (te.tier = 'RED'::text OR te.flag = 'DELAY_TECHNIQUE'::text)
         LIMIT 10) AS red_techniques,
    ( SELECT jsonb_agg(jsonb_build_object('name', t.name, 'category', t.category, 'belt', t.belt) ORDER BY t.category, t.name) AS jsonb_agg
           FROM technique_eligibility te
             JOIN techniques t ON t.id = te.technique_id
          WHERE te.user_id = u.id AND te.assessment_id = a.id AND te.tier = 'GREEN'::text AND te.flag IS NULL) AS green_techniques,
    ( SELECT jsonb_agg(jsonb_build_object('name', t.name, 'category', t.category, 'belt', t.belt, 'limiting_joints', te.limiting_joints) ORDER BY t.category, t.name) AS jsonb_agg
           FROM technique_eligibility te
             JOIN techniques t ON t.id = te.technique_id
          WHERE te.user_id = u.id AND te.assessment_id = a.id AND te.tier = 'YELLOW'::text AND te.flag IS NULL) AS yellow_techniques,
    ( SELECT jsonb_agg(jsonb_build_object('joint', p.joint_key, 'rank', p.priority_rank, 'exercise',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.name, '\s*[\u2014\u2013]\s*'::text, ', '::text, 'g'::text)
                    ELSE e.name
                END, 'type', e.exercise_type, 'sets', e.sets, 'reps',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.reps, '\s*[\u2014\u2013]\s*'::text, ', '::text, 'g'::text)
                    ELSE e.reps
                END, 'cue',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.coaching_cue, '\s*[\u2014\u2013]\s*'::text, ', '::text, 'g'::text)
                    ELSE e.coaching_cue
                END) ORDER BY p.priority_rank) AS jsonb_agg
           FROM protocols p
             JOIN exercises e ON e.id = p.exercise_id
          WHERE p.user_id = u.id AND p.assessment_id = a.id) AS protocol,
    ( SELECT jsonb_agg(jsonb_build_object('name', gp.name, 'path_mode', gp.path_mode, 'techniques', gp.techniques, 'created_at', gp.created_at) ORDER BY gp.created_at DESC) AS jsonb_agg
           FROM ( SELECT gp2.id,
                    gp2.user_id,
                    gp2.name,
                    gp2.description,
                    gp2.path_mode,
                    gp2.techniques,
                    gp2.created_at,
                    gp2.updated_at
                   FROM game_plans gp2
                  WHERE gp2.user_id = u.id
                  ORDER BY gp2.created_at DESC
                 LIMIT 5) gp) AS saved_game_plans
   FROM users u
     LEFT JOIN LATERAL ( SELECT assessments.id,
            assessments.user_id,
            assessments.assessed_at,
            assessments.rom_total,
            assessments.rom_percentile,
            assessments.worst_joints,
            assessments.red_flag_triggered,
            assessments.red_flag_reasons,
            lower(COALESCE(assessments.sport, ''::text)) = ANY (ARRAY['general'::text, 'base'::text]) AS is_base
           FROM assessments
          WHERE assessments.user_id = u.id AND assessments.check_kind IS DISTINCT FROM 'quick'::text
          ORDER BY assessments.assessed_at DESC
         LIMIT 1) a ON true;

CREATE OR REPLACE FUNCTION public.persist_protocols_for_assessment(p_assessment_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  a public.assessments%ROWTYPE;
  v_written int := 0;
  v_joints text[];
  v_ranked text[];
BEGIN
  SELECT * INTO a FROM public.assessments WHERE id = p_assessment_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'assessment_not_found');
  END IF;

  DELETE FROM public.protocols WHERE assessment_id = p_assessment_id;

  INSERT INTO public.protocols (assessment_id, user_id, exercise_id, joint_key, priority_rank)
  SELECT p_assessment_id, a.user_id, x.exercise_id, x.joint_key, x.priority_rank
  FROM (
    WITH ranked AS (
      SELECT r.joint_key AS key, r.priority_rank AS rank
      FROM public.protocol_joint_ranking(p_assessment_id) r
    ),
    aliases AS (
      SELECT r.key, r.rank, unnest(CASE r.key
        WHEN 'hip_abd' THEN ARRAY['hip_abd','hip_abduction']
        WHEN 'hip_flex' THEN ARRAY['hip_flex','hip_flexion']
        WHEN 'shoulder_flex' THEN ARRAY['shoulder_flex','shoulder_flexion']
        WHEN 'lumbar_flex' THEN ARRAY['lumbar_flex','lumbar_flexion']
        WHEN 'lumbar_ext' THEN ARRAY['lumbar_ext','lumbar_extension']
        WHEN 'cervical_rot' THEN ARRAY['cervical_rot','cervical_rotation']
        WHEN 'cervical_ext' THEN ARRAY['cervical_ext','cervical_extension']
        WHEN 'cervical_flex' THEN ARRAY['cervical_flex','cervical_flexion']
        WHEN 'cervical_lat' THEN ARRAY['cervical_lat','cervical_lateral_flexion']
        ELSE ARRAY[r.key] END) AS joint_key_alias
      FROM ranked r
    ),
    preferred AS (
      SELECT * FROM (VALUES
        ('ankle_df','resistance','Knee-to-Wall Mobilization'),
        ('ankle_df','stretch','Standing Gastrocnemius Stretch (Straight Knee)'),
        ('ankle_df','foam_roll','Calf Foam Roll'),
        ('hip_er','resistance','Clamshell with Band'),
        ('hip_er','stretch','Supine Figure-4 Stretch (Piriformis)'),
        ('hip_er','foam_roll','Piriformis/Glute Foam Roll'),
        ('hip_ir','resistance','Seated Banded Hip Internal Rotation'),
        ('hip_ir','stretch','90/90 Internal Rotation Stretch'),
        ('hip_ir','foam_roll','TFL/Lateral Hip Foam Roll'),
        ('hip_abd','resistance','Side-Lying Hip Abduction with Band'),
        ('hip_abd','stretch','Frog Stretch'),
        ('hip_abd','foam_roll','Adductor/Inner Thigh Foam Roll')
      ) AS t(joint_key, exercise_type, name)
    ),
    candidates AS (
      SELECT DISTINCT ON (al.key, e.exercise_type, lower(trim(e.name)))
        al.key AS joint_key,
        al.rank::smallint AS priority_rank,
        e.id AS exercise_id,
        e.exercise_type,
        e.name,
        (CASE WHEN e.sets IS NOT NULL THEN 2 ELSE 0 END)
          + coalesce(length(e.reps),0)
          + coalesce(length(e.coaching_cue),0) AS richness
      FROM aliases al
      JOIN public.exercises e ON e.joint_key = al.joint_key_alias
      WHERE e.sports @> ARRAY['general']::text[]
        AND e.exercise_type IN ('resistance','stretch','foam_roll')
      ORDER BY al.key, e.exercise_type, lower(trim(e.name)),
        (CASE WHEN e.sets IS NOT NULL THEN 2 ELSE 0 END)
          + coalesce(length(e.reps),0)
          + coalesce(length(e.coaching_cue),0) DESC
    )
    SELECT DISTINCT ON (c.joint_key, c.exercise_type)
      c.joint_key, c.priority_rank, c.exercise_id
    FROM candidates c
    LEFT JOIN preferred p
      ON p.joint_key = c.joint_key AND p.exercise_type = c.exercise_type
    ORDER BY c.joint_key, c.exercise_type,
      CASE WHEN p.name IS NOT NULL AND c.name = p.name THEN 0 ELSE 1 END,
      c.richness DESC,
      c.name
  ) x;

  GET DIAGNOSTICS v_written = ROW_COUNT;
  SELECT coalesce(array_agg(DISTINCT joint_key ORDER BY joint_key), ARRAY[]::text[])
    INTO v_joints FROM public.protocols WHERE assessment_id = p_assessment_id;
  SELECT coalesce(array_agg(r.joint_key ORDER BY r.priority_rank), ARRAY[]::text[])
    INTO v_ranked FROM public.protocol_joint_ranking(p_assessment_id) r;

  RETURN jsonb_build_object('ok', true, 'written', v_written, 'joints', to_jsonb(v_joints), 'ranked', to_jsonb(v_ranked));
END;
$function$;

drop view if exists public.exercises_base;
drop table if exists public.exercise_base_copy;

do $check$
begin
  if md5(pg_get_viewdef('public.rombot_context'::regclass, true)) is distinct from '5d1e048164a311c482a6ba605c023349' then
    raise exception 'rombot_context did not return to the Nov 30 2026 definition';
  end if;
  if md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc)) is distinct from 'c664f74c007de78be1959465bea72b4b' then
    raise exception 'persist_protocols_for_assessment did not return to the Nov 30 2026 definition';
  end if;
end $check$;
