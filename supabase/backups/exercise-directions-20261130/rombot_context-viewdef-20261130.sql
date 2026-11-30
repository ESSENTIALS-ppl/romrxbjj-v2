-- Live public.rombot_context (security_invoker=true), pg_get_viewdef(.., true), md5 5d1e048164a311c482a6ba605c023349, read Nov 30 2026.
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