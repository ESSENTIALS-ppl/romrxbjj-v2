-- Decision 1 Permanent Lock: Hip Flexion = Straight-Leg Raise (70 deg)
-- Jim Scott lock (Dec 27, 2026, 9:46 PM ET, Sable transcript t4465u)
-- Spec: /workspace/research/slr-hip-flexion-lock-20261227/SLR-HIP-FLEXION-LOCK-SPEC-v1.md
-- Remap: bb-69-slr-remap-v1.json (63 remapped 50-75 deg, 6 NULL, 22 limiting_joint, 19 rom_note)
-- +BJJ 6 hip_flex_min rows (25-63 deg) are already SLR-compatible and stay untouched.

CREATE OR REPLACE FUNCTION public.hip_flex_target(p_sex text DEFAULT NULL::text)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$ SELECT 70::numeric $function$;

UPDATE public.scoring_cutovers
SET note = 'Decision 1 SLR lock (Dec 27, 2026): hip flexion scored as Straight-Leg Raise (target from hip_flex_target(), 70 deg) for assessments created at or after this time'
WHERE key = 'hip_flex_scored';

CREATE OR REPLACE FUNCTION public.compute_joint_scores(p_assessment_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  -- (superseded by FG-36 Nov 2 2026) Decision 1 permanent lock (Jim, Dec 27 2026): hip flexion is always Straight-Leg Raise (target 70 deg via hip_flex_target()).
  -- true = hip flexion is stored on the assessment but gets NO joint_scores row (no band, not in the /100, never a weak spot).
  -- Set to false to restore the old behavior. Retired when the sex-specific norm engine (romrxbjj-v2 #74) ships.
  c_hip_flex_unscored boolean := true;   -- FG-36: no longer a constant flag; decided per assessment by the cutover below (true only for pre-cutover assessments)
  v_written int := 0;
  v_cut timestamptz;
  v_created timestamptz;
  v_a jsonb;
BEGIN
  SELECT to_jsonb(a) INTO v_a FROM public.assessments a WHERE a.id = p_assessment_id;
  -- FG-36 (Nov 2 2026): hip flexion is scored for assessments created at or after the cutover only. Older assessments keep
  -- exactly the rows they have today (no hip_flex row), even if this function is re-run (recompute_user_eligibility does that).
  SELECT effective_at INTO v_cut FROM public.scoring_cutovers WHERE key = 'hip_flex_scored';
  v_created := (v_a ->> 'created_at')::timestamptz;
  c_hip_flex_unscored := NOT (v_cut IS NOT NULL AND v_created IS NOT NULL AND v_created >= v_cut);
  IF v_a IS NULL THEN
    RETURN jsonb_build_object('status','assessment_not_found','assessment_id',p_assessment_id);
  END IF;

  WITH bilateral(joint_key, lcol, rcol, target) AS (
    VALUES
      ('hip_er','hip_er_l','hip_er_r',23::numeric),  -- Oct 21 2026 range reset (PMIDs 9742472, 1881956): was 29
      ('hip_ir','hip_ir_l','hip_ir_r',24),  -- Oct 21 2026 range reset (PMIDs 9742472, 1881956): was 26
      ('hip_abd','hip_abd_l','hip_abd_r',40),  -- Oct 6 2026: was 90
      ('hip_flex','hip_flex_l','hip_flex_r',public.hip_flex_target()),  -- Decision 1 SLR lock: target comes from public.hip_flex_target() (70 deg, Straight-Leg Raise)
      ('shoulder_er','shoulder_er_l','shoulder_er_r',85),  -- Oct 6 2026 8:19 PM: standing goal-post test (was 40 tucked elbow; 90 before)
      ('shoulder_flex','shoulder_flex_l','shoulder_flex_r',141),  -- Oct 21 2026 range reset (PMIDs 33046038): was 140
      ('ankle_df','ankle_df_l','ankle_df_r',6.1),  -- Oct 21 2026 range reset (PMIDs 41723909): was 6 cm
      ('cervical_rot','cervical_rot_l','cervical_rot_r',70),  -- Oct 6 2026: was 80 (Swinkels 2014)
      ('cervical_lat','cervical_lat_l','cervical_lat_r',37)  -- Oct 21 2026 range reset (PMIDs 23829201, 32626769, 33868830, 39677250): was 38
  ),
  single(joint_key, col, target) AS (
    VALUES
      ('lumbar_flex','lumbar_flex',60::numeric),
      ('lumbar_ext','lumbar_ext',25),
      ('cervical_flex','cervical_flex',39),  -- Oct 21 2026 range reset (PMIDs 23829201, 32626769, 33868830, 39677250): was 50
      ('cervical_ext','cervical_ext',48)  -- Oct 21 2026 range reset (PMIDs 23829201, 32626769, 33868830, 39677250): was 60
  ),
  bi AS (
    SELECT b.joint_key, (v_a ->> b.lcol)::numeric AS left_value, (v_a ->> b.rcol)::numeric AS right_value, b.target FROM bilateral b
  ),
  si AS (
    SELECT s.joint_key, (v_a ->> s.col)::numeric AS left_value, NULL::numeric AS right_value, s.target FROM single s
  ),
  u AS (SELECT * FROM bi UNION ALL SELECT * FROM si),
  scored AS (
    SELECT joint_key, left_value, right_value, target,
      CASE WHEN left_value IS NOT NULL AND right_value IS NOT NULL THEN LEAST(left_value, right_value) WHEN left_value IS NOT NULL THEN left_value WHEN right_value IS NOT NULL THEN right_value ELSE NULL END AS worse,
      CASE WHEN left_value IS NOT NULL AND right_value IS NOT NULL AND GREATEST(left_value,right_value) > 0 THEN ROUND(ABS(left_value - right_value) / GREATEST(left_value, right_value) * 100, 2) ELSE NULL END AS asymmetry_pct
    FROM u
  ),
  final AS (
    SELECT joint_key, left_value, right_value, asymmetry_pct,
      public.t1_joint_band(joint_key, worse, target) AS score  -- T1 option A (rebased Oct 21 2026): buffer on hip_abd, cervical_rot, shoulder_er only
    FROM scored WHERE worse IS NOT NULL AND NOT (c_hip_flex_unscored AND joint_key = 'hip_flex')
  ),
  ins AS (
    INSERT INTO public.joint_scores (assessment_id, joint_key, score, left_value, right_value, asymmetry_pct, asymmetry_flag)
    SELECT p_assessment_id, joint_key, score, left_value, right_value, asymmetry_pct, NULL FROM final
    ON CONFLICT (assessment_id, joint_key) DO UPDATE SET score = EXCLUDED.score, left_value = EXCLUDED.left_value, right_value = EXCLUDED.right_value, asymmetry_pct = EXCLUDED.asymmetry_pct
    RETURNING 1
  )
  SELECT count(*) INTO v_written FROM ins;

  DELETE FROM public.joint_scores js
  WHERE js.assessment_id = p_assessment_id
    AND js.joint_key NOT IN (
      SELECT joint_key FROM (
        WITH bilateral(joint_key, lcol, rcol) AS (
          VALUES ('hip_er','hip_er_l','hip_er_r'),('hip_ir','hip_ir_l','hip_ir_r'),('hip_abd','hip_abd_l','hip_abd_r'),('hip_flex','hip_flex_l','hip_flex_r'),('shoulder_er','shoulder_er_l','shoulder_er_r'),('shoulder_flex','shoulder_flex_l','shoulder_flex_r'),('ankle_df','ankle_df_l','ankle_df_r'),('cervical_rot','cervical_rot_l','cervical_rot_r'),('cervical_lat','cervical_lat_l','cervical_lat_r')
        ),
        single(joint_key, col) AS (
          VALUES ('lumbar_flex','lumbar_flex'),('lumbar_ext','lumbar_ext'),('cervical_flex','cervical_flex'),('cervical_ext','cervical_ext')
        )
        SELECT joint_key FROM bilateral WHERE ((v_a ->> lcol) IS NOT NULL OR (v_a ->> rcol) IS NOT NULL) AND NOT (c_hip_flex_unscored AND joint_key = 'hip_flex')
        UNION ALL
        SELECT joint_key FROM single WHERE (v_a ->> col) IS NOT NULL
      ) present
    );

  RETURN jsonb_build_object('status','ok','assessment_id',p_assessment_id,'written',v_written);
END;
$function$
;

-- Remap all 69 +Bodybuilding techniques from bent-knee (80-115 deg) to Straight-Leg Raise (50-75 deg / NULL)
UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = 'c3e6a942-e4d4-4426-8c77-325e93c1ba91'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = '9497504c-2327-455d-a42e-a9d25a74a248'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;

UPDATE public.techniques
  SET hip_flex_min = 64
  WHERE id = 'a84faae8-5815-440d-bf50-fde220986ed9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 65,
      rom_note = 'Strict torso-parallel row from the floor asks for strong straight-leg hip flexion to hold a steady hinge.'
  WHERE id = '2b548c3e-242c-4d96-a08c-8b4252ca4488'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 58
  WHERE id = '89ef0764-a6bb-470b-a120-3a0c1897ff57'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 80;

UPDATE public.techniques
  SET hip_flex_min = 58
  WHERE id = '667c29f5-47fd-4b3a-9906-27d1274c41a8'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'hip_flex'
  WHERE id = 'b080e504-83d4-4335-9957-ad07bc7d0234'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'hip_flex'
  WHERE id = '283cf14b-1819-429a-beaa-73f95b0508ab'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'hip_flex'
  WHERE id = '240b1758-7f1b-4bf9-92a6-5f4cc50d2322'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'hip_flex'
  WHERE id = 'f2c9f969-36d1-4371-b987-d6cd024c6d66'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = '00d68776-7e45-4fac-ac01-816e437992ad'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 52
  WHERE id = '360c8742-3834-4915-8b51-0b0427530347'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = '7beddbb8-c87c-4d6d-a2ba-b0e37a3a74e9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 62
  WHERE id = '33c974e4-de3b-4e42-adad-ed7f1315259e'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 98;

UPDATE public.techniques
  SET hip_flex_min = 55
  WHERE id = 'd696e341-a07f-4a9c-a1b0-6e9a9c102c14'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = '27c3a1c7-72fb-464a-9bb5-23ffae8af533'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 62
  WHERE id = 'ea8713bc-fa1f-4881-9465-8b8fd4207c40'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 92;

UPDATE public.techniques
  SET hip_flex_min = 58
  WHERE id = '9598fdaf-6ff7-47f2-bb1a-37ba00609e6f'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 98;

UPDATE public.techniques
  SET hip_flex_min = 72,
      limiting_joint = 'hip_flex',
      rom_note = 'Dead-hang straight-leg raise asks for full overhead shoulder flexion to hang comfortably plus strong active straight-leg hip flexion.'
  WHERE id = '901fa048-fba1-45b0-a8c9-b2049068e892'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 108;

UPDATE public.techniques
  SET hip_flex_min = 75,
      rom_note = 'Supported L-sit asks for high active straight-leg hip flexion and strong hip-flexor and core compression to hold legs horizontal.'
  WHERE id = '0d2ed72c-877f-44a7-aa7d-fdfe9e524a91'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 110;

UPDATE public.techniques
  SET hip_flex_min = 55
  WHERE id = 'e9155383-4043-4178-9e56-80f5958426b7'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 55
  WHERE id = 'f4754b22-178c-437f-a269-b65e522bb24b'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 80;

UPDATE public.techniques
  SET hip_flex_min = 68,
      rom_note = 'Full-body V-up asks for active straight-leg hip flexion to lift the legs and overhead shoulder reach at the bottom.'
  WHERE id = '31ac210a-1031-40a3-b657-810cf285a757'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 102;

UPDATE public.techniques
  SET hip_flex_min = 55
  WHERE id = 'b4d2eec7-a4e2-4daa-9383-7ff8839148f9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = 'da33a813-68cf-49a4-a543-d55455d09963'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'hip_er',
      rom_note = 'Wider, deeper glute-biased back squat asks for strong hip rotation, steady hip flexion control, moderate ankle bend, and upper-back bar hold.'
  WHERE id = 'e34b16f7-bfd4-46aa-a62c-220de3ec5b58'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 108;

UPDATE public.techniques
  SET hip_flex_min = 65
  WHERE id = 'b3c388ae-ed0e-4c74-9162-b47f21a39282'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 92;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      limiting_joint = NULL,
      rom_note = 'Bench-supported glute bridge keeps the knees bent throughout and drives into hip extension at lockout, with no straight-leg hip flexion, ankle, or shoulder demand.'
  WHERE id = 'b4ef6126-4e50-4116-a89b-71ebca4c5a3a'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 52,
      limiting_joint = 'ankle_df'
  WHERE id = 'd814ac5d-4345-4fd4-bd72-b40461640c40'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = '42a49d68-f83d-4266-91fd-53ce560dd64e'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;

UPDATE public.techniques
  SET hip_flex_min = 62
  WHERE id = 'f38f2cd1-b4aa-478a-b73c-2ed1c4f6a257'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;

UPDATE public.techniques
  SET hip_flex_min = 55,
      rom_note = 'Longer stance and slight forward torso lean shift focus to the glutes, asking for comfortable front-hip flexion control with moderate ankle bend.'
  WHERE id = '80e5e8ff-0501-4985-b55d-c054946e941a'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 105;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      limiting_joint = NULL,
      rom_note = 'Accessible bent-knee glute bridge with a dumbbell across the hips; drives into controlled hip extension with no straight-leg hip flexion demand.'
  WHERE id = '013fdb60-b835-4b7a-9e5f-5694baceec02'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 64
  WHERE id = 'b11f835c-6699-4dea-92cb-be935e5e2f52'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 64
  WHERE id = 'c3be4abb-65dd-4802-b66b-5f62f0c529e7'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 92;

UPDATE public.techniques
  SET hip_flex_min = 52
  WHERE id = 'ca4501ac-b174-4e86-9e8c-a52beaaabdca'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = 52
  WHERE id = '7ebd3f79-19c6-4d21-b02d-9f2e2c4844f9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 98;

UPDATE public.techniques
  SET hip_flex_min = 62
  WHERE id = '40e000c6-a453-4e17-9564-6f31826a2f99'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      limiting_joint = NULL,
      rom_note = 'Floor-based bent-knee bodyweight bridge focuses on glute squeeze at lockout with no straight-leg hip flexion demand.'
  WHERE id = '251027a4-8a7a-40f2-b151-6ad4ffa60dfb'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 80;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      rom_note = 'Seated outer-glute machine keeps the knees bent comfortably and asks for mild hip external rotation.'
  WHERE id = '7331a715-c4aa-4063-aa2c-832150b874a4'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      limiting_joint = NULL,
      rom_note = 'Belt-loaded glute machine sets a stable bent-knee path into hip extension with no straight-leg hip flexion demand.'
  WHERE id = '46d62297-dbd1-4242-bd57-e3f9d9c58066'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 64
  WHERE id = '7a4f0260-86f2-48b7-b243-102ddc6a5954'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 55,
      rom_note = 'Seated position flexes the hips with straight knees at the start of each curl, asking for comfortable hamstring length.'
  WHERE id = 'd7b80df2-73a2-43c6-8a72-f86e09e6daac'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 85;

UPDATE public.techniques
  SET hip_flex_min = 55,
      limiting_joint = 'ankle_df'
  WHERE id = '2fd2403a-b63d-4ee4-9620-4ccc539d66f9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 105;

UPDATE public.techniques
  SET hip_flex_min = 68,
      rom_note = 'Straighter-knee hinge deepens the hamstring stretch and asks for strong straight-leg hip flexion.'
  WHERE id = '893b48f9-c780-4a6c-a3f7-97743bc4184d'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 58
  WHERE id = '3afbb171-97ca-4a95-b433-b1193ed9b6d5'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 98;

UPDATE public.techniques
  SET hip_flex_min = 52,
      limiting_joint = 'shoulder_er'
  WHERE id = 'e61cddbe-5461-4e1b-b949-59ceec096e86'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 98;

UPDATE public.techniques
  SET hip_flex_min = 55,
      limiting_joint = 'ankle_df'
  WHERE id = '0844b1b5-58cb-4a44-b3e7-9919b293c5f2'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 105;

UPDATE public.techniques
  SET hip_flex_min = 55,
      limiting_joint = 'ankle_df'
  WHERE id = 'a2303809-aa31-491e-b3fa-a438aad09fdb'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 108;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = 'bf6b928b-b899-4eb9-9f72-b23a49dad63f'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 52
  WHERE id = '274998fb-3c8b-4726-9e1e-8d209b6720da'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = 54
  WHERE id = 'd69df7d8-f9f6-4cd8-ac54-593ae18b1f96'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 102;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = 'c71b26dc-ebdb-43ca-bc5c-ea766d089108'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 50,
      limiting_joint = 'ankle_df'
  WHERE id = '961f5441-cf73-454b-a1b4-c750071e5362'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 60,
      rom_note = 'Vertical torso and front-rack hold ask for high ankle bend, steady posterior-chain hip control, and shoulder external rotation to keep elbows up.'
  WHERE id = 'f9cfe582-48dc-471e-8656-9d8260a13999'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 115;

UPDATE public.techniques
  SET hip_flex_min = 55,
      limiting_joint = 'ankle_df'
  WHERE id = '84d3fbcd-5952-47a0-8b2b-b063f1bc361b'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 105;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = '22249ea3-eea2-4d3f-8720-74adfb59253e'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 102;

UPDATE public.techniques
  SET hip_flex_min = 58,
      rom_note = 'Upright barbell squat asks for solid ankle bend, comfortable hip flexion control, and shoulder external rotation to hold the bar on the upper back.'
  WHERE id = '0cbc1e33-b71c-41be-9add-49a34945b7e9'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 110;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = 'fcdc7283-e991-4e2a-a88d-3bb02a4a8e08'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 95;

UPDATE public.techniques
  SET hip_flex_min = 50,
      limiting_joint = 'ankle_df'
  WHERE id = '9def5bd7-ab40-4bdf-98b0-60cf5eba1193'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = 50
  WHERE id = '5846c1f7-f993-4582-8714-d5631004640e'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 102;

UPDATE public.techniques
  SET hip_flex_min = 56
  WHERE id = 'd28fd9c5-0ffb-49e2-940c-f11d84d496b3'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 105;

UPDATE public.techniques
  SET hip_flex_min = 50,
      limiting_joint = 'ankle_df'
  WHERE id = '4c51a630-6ca4-4b05-800f-6cd0ce14120c'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = 50,
      rom_note = 'Arcing sled path pushes knees forward into deep quad stretch, asking for strong ankle dorsiflexion and steady pelvic control.'
  WHERE id = 'e6d720c0-5cea-4a5e-9a1c-705e07dc0bed'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 108;

UPDATE public.techniques
  SET hip_flex_min = 60,
      rom_note = 'Deep single-leg squat asks for near-full ankle dorsiflexion and comfortable straight-leg hip flexion to hold the free leg forward.'
  WHERE id = 'ef2381f7-fca8-4bab-9901-8af8281c5a67'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 115;

UPDATE public.techniques
  SET hip_flex_min = 50,
      limiting_joint = 'ankle_df'
  WHERE id = 'd4955644-cd4f-49fb-b8d3-88afa3b0505f'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 100;

UPDATE public.techniques
  SET hip_flex_min = NULL,
      limiting_joint = 'ankle_df',
      rom_note = 'Supported isometric hold with knees bent near 90 degrees asks for modest ankle dorsiflexion and no straight-leg hip flexion or shoulder demand.'
  WHERE id = 'c00535f2-aee7-4b15-86e6-09a30658e56f'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 90;

UPDATE public.techniques
  SET hip_flex_min = 58,
      limiting_joint = 'ankle_df',
      rom_note = 'Bar in the elbow crease removes overhead and rack shoulder demands, focusing mobility needs on ankle bend and steady hip flexion control.'
  WHERE id = '86aa7efb-f031-4eac-845a-2eae3f93ef91'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 110;

UPDATE public.techniques
  SET hip_flex_min = 60
  WHERE id = '38f72d95-f52c-4694-8215-40dad155d498'::uuid AND sport = 'bodybuilding' AND hip_flex_min = 88;
