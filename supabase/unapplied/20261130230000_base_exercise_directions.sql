-- UNAPPLIED. 20261130230000_base_exercise_directions (Grant 5:09 PM ET + Jim 5:11 PM ET, Nov 30 2026). Lives in supabase/unapplied, so the CLI never pushes it.
-- Apply only through Supabase MCP apply_migration, and only after Jim's yes. Revert: 20261130230000_base_exercise_directions.revert.sql (same folder).
-- Revert note: the revert puts the old definitions back; it does not touch protocols rows saved while this was live.
--
-- Base-only exercise directions. The 149 exercises rows are shared with the BJJ app (every row is tagged bjj and general),
-- so this migration does NOT change public.exercises at all. It adds:
--   1) public.exercise_base_copy: Base override rows keyed by exercises.id (73 new texts for the rows Base shows,
--      53 duplicate rows taken out of the Base library, 25 rows carrying Quinn's fixes per Grant's 5:17 PM calls).
--   2) public.exercises_base: a security-invoker view = exercises with the Base text where an override exists (shared text
--      otherwise) and the retired rows without 'general' in sports. The Base app reads this view instead of exercises.
--   3) public.rombot_context: the protocol list uses the Base override text for Base assessments only (a.is_base); sport
--      assessments (BJJ) keep exactly the shared exercises text. Every other column is unchanged.
--   4) public.persist_protocols_for_assessment: for Base assessments only, rows retired from the Base library are not
--      candidates (today 6 twin pairs tie on richness and the pick depends on row order). Sport assessments unchanged.
--   5) Jim #3 (Nov 30 2026 5:13 PM CT): the 8 low back moves (14 rows with their twins) are removed from Base:
--      exercise_base_copy.removed_from_base = true (no Base text, out of the Base library), left out of exercises_base, left out
--      of the Base ROMBot protocol list in rombot_context, never picked for a Base protocol. The shared rows stay (BJJ/BB).
-- Not touched: public.exercises rows, existing protocols rows, the BJJ app.
-- Source: supabase/staging/exercise-directions-20261130/base-directions-staging-20261130-v5.json (same rows).

do $guard$
declare t text; s text; v text;
begin
  select md5(string_agg(concat_ws('|',id::text,joint_key,exercise_type,name,coalesce(sets::text,''),coalesce(reps,''),coalesce(coaching_cue,''),coalesce(video_url,'')), E'\n' order by id)),
         md5(string_agg(id::text||'|'||array_to_string(sports,','), E'\n' order by id))
    into t, s from public.exercises;
  v := md5(pg_get_viewdef('public.rombot_context'::regclass, true));
  if t is distinct from 'e6ddab91e6a22ad9a2de51d114e94b6b' or s is distinct from '9162c0af5f5f2fc1fff9e1f0f6dd0627' then
    raise exception 'exercises changed since the staging build (text % sports %); rebuild the staging file first', t, s;
  end if;
  if v is distinct from '5d1e048164a311c482a6ba605c023349' then
    raise exception 'rombot_context changed since Nov 30 2026 (viewdef md5 %); rebuild this migration first', v;
  end if;
  v := md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc));
  if v is distinct from 'c664f74c007de78be1959465bea72b4b' then
    raise exception 'persist_protocols_for_assessment changed since Nov 30 2026 (md5 %); rebuild this migration first', v;
  end if;
end $guard$;

create table public.exercise_base_copy (
  exercise_id uuid primary key references public.exercises(id) on delete cascade,
  text_override boolean not null,
  coaching_cue text,
  sets smallint,
  reps text,
  in_base_library boolean not null default true,
  removed_from_base boolean not null default false,
  review_status text not null check (review_status in ('PROPOSED', 'PENDING-QUINN', 'APPROVED')),
  review_note text,
  source text not null default 'base-directions-staging-20261130-v5',
  updated_at timestamptz not null default now(),
  check (text_override or (coaching_cue is null and sets is null and reps is null)),
  check (not removed_from_base or (not text_override and not in_base_library))
);
comment on table public.exercise_base_copy is 'ROMRx Base directions (Nov 30 2026). Base app + Base ROMBot read it through exercises_base / rombot_context. BJJ reads exercises unchanged.';
alter table public.exercise_base_copy enable row level security;
create policy "exercise_base_copy: public read" on public.exercise_base_copy for select using (true);
revoke insert, update, delete, truncate on public.exercise_base_copy from anon, authenticated;
grant select on public.exercise_base_copy to anon, authenticated;

insert into public.exercise_base_copy (exercise_id, text_override, coaching_cue, sets, reps, in_base_library, removed_from_base, review_status, review_note) values
  ('026710a8-574c-47ee-905b-8f68aaa35d87', true, $t$1. Lie on your back and cross one ankle over the other thigh, near the knee.
2. Keep your head and shoulders relaxed and pull the bottom thigh toward your chest, then hold the stretch.
3. Switch sides.$t$, null, $t$2-3 sets x 30-60 sec each side$t$, true, false, 'PROPOSED', null),
  ('044c7c8f-edaf-44e1-a965-795da3218a6b', true, $t$Start on your hands and knees with a band at one ankle, anchored to the side. Turn your foot out against the band so your hip turns in. Return slowly.
Switch sides.$t$, null, $t$10 reps each side$t$, true, false, 'PROPOSED', $t$Grant call 5: shown row keeps its current wording (cue and dose); Grant 5:37 PM ET: "Switch sides." added as the last step, no other word changed.$t$),
  ('05109bc5-7177-42bc-b7d3-d51b79fa8417', true, $t$1. Lie face down with your arms overhead in a Y shape and your thumbs up.
2. Draw your shoulder blades down and lift your arms off the floor.
3. Lower slowly.$t$, 3, $t$10-12 reps$t$, true, false, 'PROPOSED', null),
  ('0a16922b-df42-4666-9aa3-82f761695729', false, null, null, null, false, false, 'PROPOSED', null),
  ('0b0c89a9-733a-4c75-b26e-eee22057f187', true, $t$1. Sit up straight with your chin slightly tucked.
2. Use the fingers of one hand to press your chin gently back.
3. Cup the back of your head with your other hand and press gently down at the base of your skull, then hold the stretch.$t$, null, $t$2-3 sets x 30 sec$t$, true, false, 'PROPOSED', null),
  ('0c819a47-e9fb-4aed-bb5d-042ab7aac7ef', true, $t$1. Lie on your side with a band above your knees and your hips stacked.
2. Lift your top leg toward the ceiling, leading with your heel.
3. Lower slowly.
4. Switch sides.$t$, 3, $t$15 reps each side$t$, true, false, 'PROPOSED', null),
  ('0cd8fcef-58a5-48e4-9fa5-57fe4f7d27eb', false, null, null, null, false, false, 'PROPOSED', null),
  ('1598c5f1-cafe-48f1-99ae-9100bfdf86a6', false, null, null, null, false, false, 'PROPOSED', null),
  ('16e35543-df13-482d-8956-d7cc152b4185', false, null, null, null, false, false, 'PROPOSED', null),
  ('18390c0a-b4ee-426d-8f82-4461fb451450', true, $t$1. Start on your hands and knees with your head in line with your back.
2. Slide your chin back.
3. Slowly look up a little, then return.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10-12 reps$t$, true, false, 'PROPOSED', null),
  ('183cbb16-f81c-422e-a99e-993a7e9b6540', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded. Shared text unchanged; BJJ/BB unaffected.$t$),
  ('1ab46629-07fa-4023-b5d1-5f1e5e497f73', false, null, null, null, false, false, 'PROPOSED', null),
  ('1e651e90-c87a-4395-aabd-cd7fc658d394', false, null, null, null, false, false, 'PROPOSED', null),
  ('200002ba-9d77-4673-8b7e-20de965d0365', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded. Shared text unchanged; BJJ/BB unaffected.$t$),
  ('20a618ff-daaa-4181-ad97-252e47c765c7', true, $t$1. Sit on the roller and cross one ankle over the other knee (figure-4 position).
2. Lean toward the side of the crossed leg.
3. Roll slowly from the hip to the sit bone.
4. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('21be5fde-6b4a-405f-8b81-b173bcafee91', true, $t$1. Stand with your back against a wall and your forearms on the wall at shoulder height, elbows bent.
2. Slide your arms slowly up the wall, then back down.$t$, 3, $t$10-12 reps$t$, true, false, 'PROPOSED', null),
  ('251f72c2-367f-44b6-b5b9-56c9d1831ec5', true, $t$1. Anchor a band low behind you and loop it over the front of your ankle.
2. Step forward until the band is snug.
3. Keep your heel down and lunge your knee forward over your toes.
4. Switch sides.$t$, 3, $t$10-15 reps each side$t$, true, false, 'PROPOSED', null),
  ('273c1c14-07d3-430b-a1e5-24f976fc3f30', true, $t$1. Hold a kettlebell at your chest.
2. Squat as deep as you can with your heels down, using your elbows to push your knees out.
3. Pause at the bottom, then stand.$t$, 3, $t$8 reps$t$, true, false, 'PROPOSED', null),
  ('2816599f-4fe5-4717-b04e-b9a6f960dd1d', true, $t$1. Sit tall and hold the edge of your chair with one hand.
2. Tilt your ear toward the other shoulder and use your free hand to add a gentle pull, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('2b37d739-05c8-4a8b-a258-0b0e91336c84', true, $t$1. Sit tall with your arms relaxed by your sides.
2. Tilt your ear toward your shoulder without lifting the shoulder, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('2bcb7cf0-e306-4b6c-a97e-fce174a260a0', true, $t$1. Start on your hands and knees.
2. Widen your knees as far as feels comfortable, with the inside of your feet on the floor.
3. Lower to your forearms and gently rock your hips back.$t$, 3, $t$45-60 sec$t$, true, false, 'PROPOSED', null),
  ('2ebed7b3-075a-487b-8398-cdab7928adc0', true, $t$1. Sit tall and turn your head to one side.
2. Hold your collarbone down with your hand and tilt your chin up a little, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('313524e1-7bb0-4d7c-9cca-c588b3d593ff', true, $t$Purpose: A light neck hold, pressing your forehead forward into your hands.

Steps:
1. Sit or stand tall with your head level and your eyes forward.
2. Place both palms on your forehead.
3. Push your head forward lightly into your hands and keep your head still. Build the push slowly over 2 seconds.
4. Hold for up to 5 seconds. Breathe slowly and do not hold your breath.
5. Ease off slowly over 2 seconds, then rest.
6. Repeat up to 5 times, then rest before the next set. Keep the push light. If your jaw, face, or shoulders tense up, ease off.

Stop if you feel pain, numbness, tingling, dizziness, blurred or double vision, a new headache, or trouble speaking or swallowing. If it does not go away, see a doctor. If you think it is an emergency, call 911.

General exercise information, not medical advice.$t$, 3, $t$up to 5 reps, hold up to 5 sec each$t$, true, false, 'PROPOSED', $t$Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).$t$),
  ('32e00071-7b2f-4ea4-9767-ccf8cc5d9c9b', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded. Shared text unchanged; BJJ/BB unaffected.$t$),
  ('33c19a3a-bb3d-4402-8e09-5504fe5bae9b', true, $t$1. Lie face down with your forehead on a folded towel.
2. Gently tuck your chin and lift your head a little off the towel.
3. Lower slowly.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10 reps$t$, true, false, 'PROPOSED', null),
  ('3619e4fa-990e-488e-9342-aa275c5ecdc9', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "10 reps"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('3735b7f4-05f0-471a-b8bb-b3a503142016', true, $t$1. Sit tall and hold your collarbone down with one hand.
2. Turn your head away from that side and tilt your chin up a little, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('3785bef2-feba-401d-9dec-8a5bd332e081', false, null, null, null, false, false, 'PROPOSED', null),
  ('380403d9-ed34-4fdb-b003-2980cf6081e8', true, $t$1. Lie on your back holding a light kettlebell straight up toward the ceiling.
2. Bend the knee on the same side and roll toward the side of the straight arm.
3. Keep your eyes on the weight.
4. Switch sides.$t$, 3, $t$20-30 sec each side$t$, true, false, 'PROPOSED', null),
  ('395d553a-67f1-483a-938c-4d3be51d8623', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "2-3 min hold"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('3aa4a07e-9237-4b01-84d6-78d54edd1030', true, $t$1. Lift one knee high.
2. Open it out to the side, turning your thigh out, then take it behind you in the biggest circle you can.
3. Reverse the circle.
4. Switch sides.$t$, null, $t$3-5 reps each direction, each side$t$, true, false, 'PROPOSED', null),
  ('3dedfc9f-9000-4d7a-98a7-9bb347e1b9ab', true, $t$1. Lie on your back and cross one ankle over the other knee.
2. Keep your head down and pull the bottom thigh toward your chest, then hold the stretch.
3. Switch sides.$t$, 3, $t$30-60 sec each side$t$, true, false, 'PROPOSED', null),
  ('3f741993-b84a-486f-96f8-0c545bb46c41', false, null, null, null, false, false, 'PROPOSED', null),
  ('42612ed8-c5fd-4cc0-8c76-572937b8d97b', true, $t$1. Sit with the roller under one calf and cross your other leg on top for more pressure.
2. Roll slowly from just above your heel to just below your knee.
3. Turn your leg in and out to reach the inner and outer calf.
4. Hold on tender spots for 20-30 sec.
5. Switch sides.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('4440d1af-4c34-454f-bd7a-7e710479ce9c', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "10-15 reps (as a warm-up)"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('46d5dce7-6f3f-4d6d-b699-6dda2e813ee1', false, null, null, null, false, false, 'PROPOSED', null),
  ('4b649dfc-9dbb-48ff-94c2-a003fa2d11d5', true, $t$1. Lie on your back and pull one knee toward your chest with both hands.
2. Keep your lower back flat and gently pull toward the same-side shoulder, then hold the stretch.
3. Switch sides.$t$, null, $t$30-60 sec each side$t$, false, false, 'PROPOSED', $t$Quinn c: pair text (unchanged from the v1 proposal).$t$),
  ('4bfcae66-3f7f-44a7-b5c1-44abbe0108f5', false, null, null, null, false, false, 'PROPOSED', null),
  ('4dd07ff1-c33d-4fdf-a975-6ff488fecd22', true, $t$1. Kneel with your knees wide and your big toes touching.
2. Reach your arms forward as far as you can, then hold the stretch.
3. To stretch one side more, walk your hands to one side and hold 30-45 sec, then switch sides.$t$, null, $t$60-90 sec$t$, true, false, 'PROPOSED', null),
  ('4df3788c-5e2c-4f74-9a64-b53ce91137ae', false, null, null, null, false, false, 'PROPOSED', null),
  ('4fab4fa6-ff58-46d8-b5d4-dfbf706886ee', true, $t$1. Sit with the balls of your feet on the edge of a low step.
2. Rest a weight you can control, such as a dumbbell, on your knees.
3. Lower your heels below the step, then lift them as high as you can.
4. Lower slowly over 3 sec.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$12-15 reps$t$, true, false, 'PROPOSED', null),
  ('52c4c698-a3c2-45c7-90b1-f6fe4e72f2fc', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "3 sets x 5-8 slow reps"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('532327d6-7726-417c-a745-e1c1e232a6da', false, null, null, null, false, false, 'PROPOSED', null),
  ('577aa657-37ef-4459-acf2-f3b9b35128f7', true, $t$1. Stand with your feet wider than your shoulders and your toes turned out.
2. Hold a kettlebell at your chest.
3. Squat deep, using your elbows to push your knees out.
4. Stand back up.$t$, 3, $t$8-10 reps$t$, true, false, 'PROPOSED', null),
  ('5a1aae44-1d78-4c32-8570-82175de27d3b', true, $t$1. Lie on your back with the roller across your mid-back and your hands behind your head.
2. Breathe out and let your upper back arch over the roller.
3. Move the roller a little and repeat.

Stop if you feel pain, numbness, or tingling.$t$, null, $t$60-90 sec$t$, true, false, 'PROPOSED', null),
  ('5d367ed7-51fe-4e6f-b517-6ab5a25501f1', false, null, null, null, false, false, 'PROPOSED', null),
  ('5f27bc1e-4243-492c-ac1b-473cfa810daa', true, $t$1. Sit tall and turn your head about 45 degrees to one side.
2. Look down toward your armpit and use your hand to add a gentle pull, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30-45 sec each side$t$, true, false, 'PROPOSED', null),
  ('62a4ef1f-5ce7-4bcd-a65b-5ffe3f05ebcf', true, $t$1. Place a lacrosse ball under the back of your shoulder, between the ridge of your shoulder blade and your arm.
2. On tender spots, make small arm circles and turn your arm in and out.
3. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('664720b2-e781-4a2e-9bfd-a90723e4c908', false, null, null, null, false, false, 'PROPOSED', null),
  ('6935f410-5661-47d6-ad85-45e1c94629b8', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "10 reps"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('6e0af504-f00b-4cbb-9fa8-e8cefe63b0da', true, $t$1. Stand with your feet very wide.
2. Shift your weight to one side and bend that knee, keeping the other leg straight. Hold the stretch.
3. Switch sides.$t$, 3, $t$30 sec each side$t$, true, false, 'PROPOSED', null),
  ('71dc7ae3-9fa8-42b1-a4af-9c8626d549af', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded. Shared text unchanged; BJJ/BB unaffected.$t$),
  ('71e39cba-3732-46f7-9dc3-f4b30b94993d', true, $t$1. Sit or stand tall.
2. Move your head slowly in the biggest circle you can, staying in a comfortable range.
3. Do the same number in each direction.

Stop if you feel pain, numbness, or tingling.$t$, null, $t$3-5 reps each direction$t$, true, false, 'PROPOSED', null),
  ('73bc6dce-39f3-46cb-89c2-9b74a332df21', true, $t$1. Sit in a chair with a band around your ankles and a block between your knees.
2. Swing one foot inward against the band so your thigh turns out.
3. Return slowly.
4. Switch sides.$t$, 3, $t$10-12 reps each side$t$, true, false, 'PROPOSED', null),
  ('7461f716-5d48-478c-a9f9-8331a8269f80', false, null, null, null, false, false, 'PROPOSED', null),
  ('76e54275-d17c-4b80-8d1f-d811e198ac12', true, $t$1. Lie on your back and gently tuck your chin.
2. Keep the tuck and lift your head 1-2 inches off the floor.
3. Hold 5-10 sec, then lower slowly.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10 reps, hold 5-10 sec each$t$, true, false, 'PROPOSED', null),
  ('797f2c9d-1142-42d8-bcd9-f2c361086176', false, null, null, null, false, false, 'PROPOSED', null),
  ('79a133a5-535e-40fd-aef8-a9cd3e6654fb', false, null, null, null, false, false, 'PROPOSED', null),
  ('7a632e12-09cb-428b-bc67-d56d77772e42', true, $t$1. Face a wall and step one leg back.
2. Keep the back knee straight and the back heel down.
3. Bend your front knee and shift your hips forward, then hold the stretch.
4. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$30-60 sec each side$t$, true, false, 'PROPOSED', null),
  ('7aaaa144-4bda-46c2-947b-4977af8eee32', true, $t$1. Lie on your side with the roller under the outside of your hip.
2. Roll slowly from the hip to mid-thigh.
3. Turn your body a little forward or back to reach different angles.
4. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', $t$Grant call 1 / Quinn c: same text as its pair f9051220.$t$),
  ('7ad3baaa-4b60-4fb0-90b8-804f7f8d6a03', true, $t$1. Sit in the 90/90 position with your hands behind you.
2. Lift both knees a little and turn your hips to switch which leg is in front. Each switch is 1 rep.
3. Move slowly and with control.$t$, null, $t$8-10 reps$t$, true, false, 'PROPOSED', null),
  ('7bae33a2-0469-4266-808e-8e641866e34d', false, null, null, null, false, false, 'PROPOSED', null),
  ('7d2f4bf4-d43d-4dc3-8fe5-e494a8ff56ea', true, $t$1. Lie face down with your arms overhead in a Y shape and your thumbs up.
2. Draw your shoulder blades down and lift your arms off the floor.
3. Lower slowly.$t$, 3, $t$10-12 reps$t$, true, false, 'PROPOSED', null),
  ('80655a97-9482-4c40-800c-5d8b171f0a47', false, null, null, null, false, false, 'PROPOSED', null),
  ('821812cd-0392-4b68-b655-13aadd8e0d2b', true, $t$1. Lie on your back with the roller across the base of your skull.
2. Make small, slow yes nods with your chin.

Stop if you feel pain, numbness, or tingling.$t$, null, $t$60-90 sec$t$, true, false, 'PROPOSED', null),
  ('82b5d769-992b-4d65-92d8-1138c4c5bf3a', true, $t$1. Lie on your back and pull one knee toward your chest with both hands.
2. Keep your lower back flat and gently pull toward the same-side shoulder, then hold the stretch.
3. Switch sides.$t$, null, $t$30-60 sec each side$t$, true, false, 'PROPOSED', $t$Grant call 1 / Quinn c: same text as its pair 4b649dfc.$t$),
  ('83f979bc-54ba-4138-8950-1bc7695e76af', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "2-3 sets x 10-12 reps"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('862bba51-3441-47d6-b25e-f0a38cf67b6d', true, $t$Purpose: A light neck hold, pressing the side of your head into your hand.

Steps:
1. Sit or stand tall with your head level and your eyes forward.
2. Place one palm on the side of your head, just above your ear.
3. Push your head sideways lightly into your hand and keep your head still. Do not tilt your head. Build the push slowly over 2 seconds.
4. Hold for up to 5 seconds. Breathe slowly and do not hold your breath.
5. Ease off slowly over 2 seconds, then rest.
6. Repeat up to 5 times, then switch to the other side. Keep the push light. If your jaw, face, or shoulders tense up, ease off.

Stop if you feel pain, numbness, tingling, dizziness, blurred or double vision, a new headache, or trouble speaking or swallowing. If it does not go away, see a doctor. If you think it is an emergency, call 911.

General exercise information, not medical advice.$t$, 3, $t$up to 5 reps each side, hold up to 5 sec each$t$, true, false, 'PROPOSED', $t$Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).$t$),
  ('8b1e0c41-f428-41d5-b2a0-9dc6cd716efe', true, $t$1. Lie on your back holding a band with your hands shoulder-width apart, starting at your chest.
2. Raise your arms overhead toward the floor behind you.
3. Return slowly.$t$, 3, $t$30-45 sec$t$, true, false, 'PROPOSED', null),
  ('8c7c4582-1ae9-44c9-a971-40629812bad5', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "10-15 reps"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('93408743-9cb8-4f51-ba8c-50ef339439dc', true, $t$1. Sit tall and hold the edge of your chair with one hand.
2. Tilt your ear toward the other shoulder and keep your shoulder down, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$20-30 sec each side$t$, true, false, 'PROPOSED', null),
  ('95482802-8970-421e-91d2-c82c193a1929', true, $t$Purpose: A slow side tilt of the head against a light band.

Steps:
1. Anchor a light band at head height, or have a partner hold one end at head height. Check that the anchor is secure, or that your partner holds the band still and does not pull.
2. Sit or stand tall with one side facing the anchor. Hold the band against the side of your head with one hand, with only a little tension.
3. Keep your shoulders level. Slowly tilt your head away from the anchor against the band, only a short way and only as far as feels comfortable. Do not force the end of the movement.
4. Return slowly to the start.
5. Do all reps. Then turn around so your other side faces the anchor, and repeat.

Stop if you feel pain, numbness, tingling, dizziness, blurred or double vision, a new headache, or trouble speaking or swallowing. If it does not go away, see a doctor. If you think it is an emergency, call 911.

General exercise information, not medical advice.$t$, 3, $t$10 reps each side$t$, true, false, 'PROPOSED', $t$Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).$t$),
  ('95c89764-1d13-4f8a-9d0e-1858663d90eb', false, null, null, null, false, false, 'PROPOSED', null),
  ('a171e074-db53-4adf-90df-14c72aeabcbc', true, $t$1. Sit with your front leg bent at 90 degrees in front of you and your back leg bent at 90 degrees to the side.
2. Keep your back straight and lean forward over your front shin, then hold the stretch.
3. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('a77e7f01-b9e2-4c10-bc9d-bcf3992af708', true, $t$1. Lie on your side with a towel roll under your top arm and your elbow at your side.
2. Rotate your forearm up against the band.
3. Lower slowly.
4. Switch sides.$t$, 3, $t$12-15 reps each side$t$, true, false, 'PROPOSED', null),
  ('a8ddcb59-30a4-41a8-b9ce-944a35d27b49', false, null, null, null, false, false, 'PROPOSED', null),
  ('ae4df9ad-d4fa-4361-8228-a6853b7a47dc', false, null, null, null, false, false, 'PROPOSED', null),
  ('aebbe43d-2c21-47d6-9c53-08815ebf46d2', true, $t$Purpose: A slow, small neck lift while lying on your side.

Steps:
1. Lie on your side with your head resting on a folded towel so your neck stays in a straight line with your spine.
2. Keep your shoulders still and relaxed, and do not add any weight.
3. Slowly lift your head a short way toward the ceiling, only as far as feels comfortable.
4. Lower your head slowly back to the towel.
5. Do all reps, then roll over and switch sides.

Stop if you feel pain, numbness, tingling, dizziness, blurred or double vision, a new headache, or trouble speaking or swallowing. If it does not go away, see a doctor. If you think it is an emergency, call 911.

General exercise information, not medical advice.$t$, 3, $t$5 reps each side$t$, true, false, 'PROPOSED', $t$Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).$t$),
  ('b3a8f0de-d03d-43b4-bb28-bca6c2de822d', false, null, null, null, false, false, 'PROPOSED', null),
  ('b7a6e176-6780-4e8a-89e6-47e0a44067ab', true, $t$1. Lie face down on your elbows with one knee bent out to the side (frog position).
2. Place the roller crosswise under your inner thigh.
3. Roll slowly from the groin toward the knee.
4. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('b9838ba2-031e-44a8-87d7-066caea3fbd5', true, $t$1. Lie on your back with a ball or roller under the muscle between your neck and your shoulder on one side.
2. Keep the pressure light.
3. Make small, slow movements and let your head tilt gently away from that side.
4. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, null, $t$60 sec each side$t$, true, false, 'PROPOSED', null),
  ('beb5fe37-6699-4c4a-89be-7228bf62ca7f', false, null, null, null, false, false, 'PROPOSED', null),
  ('bfb3eb81-13e1-4e17-b894-56037cdf9b67', true, $t$1. Sit tall and use your fingers to hold your collarbone down on one side.
2. Tilt your ear toward the other shoulder and lift your chin a little, then hold the stretch.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$20-30 sec each side$t$, true, false, 'PROPOSED', null),
  ('c03bbcf2-cf57-4e89-be90-47a7a218d4bc', true, $t$1. Lie face down with your knees bent to 90 degrees.
2. Let your feet fall out to the sides while your hips stay flat, then hold the stretch.$t$, null, $t$60 sec$t$, true, false, 'PROPOSED', null),
  ('c1e1fe9a-c954-4c70-9108-5d8349af0583', true, $t$1. Face a wall with one foot back.
2. Bend both knees and shift your weight over the back foot.
3. Keep the back heel down, then hold the stretch.
4. Switch sides.$t$, 3, $t$30-60 sec each side$t$, true, false, 'PROPOSED', null),
  ('c439b283-e894-42f7-ae4a-5184502c0778', true, $t$1. Stand tall and hold something for balance.
2. Lift one knee high, open it out to the side, and take it behind you in the biggest circle you can.
3. Reverse the circle.
4. Switch sides.$t$, null, $t$3-5 reps each direction, each side$t$, true, false, 'PROPOSED', null),
  ('c5d092fc-c5df-494e-8e50-3bd2475d6165', true, $t$1. Anchor a band at face height.
2. Pull the band toward your face, turning your hands up and back so your thumbs point behind you.
3. Pause, then return slowly.$t$, 3, $t$12-15 reps$t$, false, false, 'PROPOSED', null),
  ('c7f04f21-eb7c-49be-90b1-305bd4526551', true, $t$1. Put a band above your knees and bend into a small squat.
2. Step to the side, keeping the band snug the whole time.
3. Take the same number of steps in each direction.$t$, 3, $t$10-15 steps each direction$t$, true, false, 'PROPOSED', null),
  ('c8af7d64-b47d-4383-889c-11dc6c26261c', false, null, null, null, false, false, 'PROPOSED', null),
  ('c939054c-b1bd-4bd6-bae7-d8f1ce781495', true, $t$1. Lie on your back and gently tuck your chin.
2. Keep the tuck and slowly turn your head to one side, then the other.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10-15 reps$t$, true, false, 'PROPOSED', null),
  ('c9e1e01d-398f-4253-8214-81dab3ecb0e7', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded. Shared text unchanged; BJJ/BB unaffected.$t$),
  ('ca864c77-9555-406d-aaae-68fd5f076dd7', true, $t$1. Lie on your side with the roller under your armpit, along your side ribs.
2. Reach your bottom arm overhead.
3. Roll from your armpit toward your mid-back.
4. Turn your body slightly forward to reach different parts of the muscle.
5. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('cd6a884c-0ced-4201-a69b-5d380b3319e2', true, $t$1. Sit with a block between your knees and a band around your feet.
2. Swing one foot outward against the band and hold for 5-7 sec.
3. Return slowly.
4. Switch sides.$t$, 3, $t$8-12 reps each side$t$, true, false, 'PROPOSED', null),
  ('cff4700b-482f-4dad-8412-638860abf23c', false, null, null, null, false, false, 'PROPOSED', null),
  ('d11f41e3-d83a-4475-882d-8649dc5be2c6', true, $t$1. Sit in the 90/90 position and lean toward your front shin, keeping your upper body tall.
2. Lift your front foot a little off the floor and hold for 5 sec.
3. Switch sides.$t$, 3, $t$8-10 reps each side$t$, true, false, 'PROPOSED', null),
  ('d1b29058-1faf-4a67-98ae-008a313cbe76', true, $t$1. Stand with your feet wider than your shoulders and your toes turned out 30-45 degrees.
2. Squat deep and use your elbows to push your knees wider at the bottom.
3. Hold 2-3 sec, then stand back up.$t$, 3, $t$8-10 reps$t$, true, false, 'PROPOSED', null),
  ('d2a0e40c-0923-4d17-95e8-21e94a2a88ad', false, null, null, null, false, false, 'PROPOSED', null),
  ('d3449ac7-5432-4706-9c1d-f4df7bba6583', false, null, null, null, false, false, 'PROPOSED', null),
  ('d9cc93bf-918f-4454-87f5-54b08348f52b', true, $t$1. Stand a few inches from a wall, facing it.
2. Keep your heel down and drive your knee toward the wall over your toes.
3. As you get closer, move your foot back a little.
4. Switch sides.$t$, 3, $t$10-15 reps each side$t$, true, false, 'PROPOSED', null),
  ('daaca529-bafa-4ac2-b9db-d5b30263b931', true, $t$1. Anchor a band at face height.
2. Pull the band toward your face, turning your hands up and back so your thumbs point behind you.
3. Pause, then return slowly.$t$, 3, $t$12-15 reps$t$, true, false, 'PROPOSED', null),
  ('dabe6739-b138-4226-b83a-9245c9a69397', true, $t$1. Anchor a band low behind you and loop it around your front ankle.
2. Drive your knee up toward your chest against the band.
3. Lower slowly.
4. Switch sides.$t$, 3, $t$12-15 reps each side$t$, true, false, 'PROPOSED', null),
  ('dd4dc9c7-9cc1-4b42-b4a5-a96277305325', true, $t$1. Sit or stand tall with one palm on the side of your head.
2. Try to turn your head into your hand without letting it move, then hold.
3. Switch sides.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10 reps each side$t$, true, false, 'PROPOSED', null),
  ('dd570c78-4804-4ee5-adba-0b70a85bf75b', true, $t$1. Lie on your side with a band above your knees and your knees bent.
2. Keep your feet together and your hips still, and lift your top knee.
3. Pause, then lower.
4. Switch sides.$t$, 3, $t$15-20 reps each side$t$, true, false, 'PROPOSED', null),
  ('ddb805a4-1ce1-41e1-843a-bb95ce599043', false, null, null, null, false, false, 'PROPOSED', null),
  ('e0203f4d-24ff-4c82-a49e-64764ea2d656', true, $t$1. Face a wall and step back with the leg you want to stretch.
2. Keep the back knee straight and the back heel down.
3. Bend your front knee and shift your hips forward, then hold the stretch.
4. Switch sides.$t$, null, $t$2-3 sets x 30-60 sec each side$t$, false, false, 'PROPOSED', null),
  ('e084514e-4bab-4261-b58d-e9cf5ba8368b', true, $t$Band at ankle anchored to side. On hands and knees. Turn your foot out against the band so your hip turns in. Let band assist return.$t$, 3, $t$10 reps each side$t$, false, false, 'PROPOSED', $t$Jim #4 (6:01 PM ET): direction line matched to the app wording (044c7c8f); other words and dose unchanged. Base only; shared text unchanged, BJJ needs its own call.$t$),
  ('e15f7c6a-ac44-4e1a-8b46-84efc3064f2d', true, $t$1. Lie on a ball placed behind your shoulder, between your shoulder blade and your arm.
2. Make small arm circles and move slowly.
3. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('e290e9a9-c8f3-487b-ad4b-f9322ab6cc1b', false, null, null, null, false, false, 'PROPOSED', null),
  ('e6485991-d345-4463-9dc9-dda8fe7537b8', false, null, null, null, false, false, 'PROPOSED', null),
  ('e7dd17d2-3a1c-478f-83a2-66a29e965739', true, $t$1. Sit in the 90/90 position and lean back a little toward your back leg.
2. Turn your belly button toward your back knee, then hold the stretch.
3. Switch sides.$t$, null, $t$30-60 sec each side$t$, true, false, 'PROPOSED', null),
  ('e946a1f2-f1a4-44b8-bb80-8e4b52f29f9d', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "30-60 sec"). Shared text unchanged; BJJ/BB unaffected.$t$),
  ('ec2a0fa3-8ca2-4c5b-b3fb-fbb56c62b1ab', true, $t$1. Put a band around the back of your head and hold both ends in front of you.
2. Slowly bring your chin toward your chest against the band.
3. Return slowly.

Stop if you feel pain, numbness, or tingling.$t$, 3, $t$10-15 reps$t$, true, false, 'PROPOSED', null),
  ('edfa33f7-a954-4b6a-9634-b79133fd4317', false, null, null, null, false, false, 'PROPOSED', null),
  ('eee9acd7-4018-4ebe-92fb-2f1a4f0ac573', true, $t$1. Lie on your back with a ball or roller under the back of your neck and upper shoulder.
2. Make small, slow movements and turn your head gently side to side.

Stop if you feel pain, numbness, or tingling.$t$, null, $t$60-90 sec$t$, true, false, 'PROPOSED', null),
  ('f651ad73-f6f1-4fdf-bd8b-ca250545e680', false, null, null, null, false, false, 'PROPOSED', null),
  ('f6fd28fb-b13b-4540-87f3-24a9cc3e7f70', true, $t$1. Place your forearms on the doorframe with your elbows at shoulder height.
2. Step through and lean your chest forward, then hold the stretch.
3. Move your arms higher or lower to stretch different parts of your chest.$t$, null, $t$3-5 sets x 30 sec$t$, true, false, 'PROPOSED', null),
  ('f9051220-d895-4cd7-9b5d-cef4d287390b', true, $t$1. Lie on your side with the roller under the outside of your hip.
2. Roll slowly from the hip to mid-thigh.
3. Turn your body a little forward or back to reach different angles.
4. Switch sides.$t$, null, $t$60-90 sec each side$t$, false, false, 'PROPOSED', $t$Quinn c: pair text (unchanged from the v1 proposal).$t$),
  ('fb85d76b-d9a5-4805-b2d7-03ef59348814', false, null, null, null, false, false, 'PROPOSED', null),
  ('fcc8298f-0bb3-41b4-b373-992ffa40a3bf', true, $t$Purpose: A light neck hold, pressing your head back into your hands.

Steps:
1. Sit or stand tall with your head level and your eyes forward.
2. Clasp both hands behind your head.
3. Push your head back lightly into your hands and keep your head still. Build the push slowly over 2 seconds.
4. Hold for up to 5 seconds. Breathe slowly and do not hold your breath.
5. Ease off slowly over 2 seconds, then rest.
6. Repeat up to 5 times, then rest before the next set. Keep the push light. If your jaw, face, or shoulders tense up, ease off.

Stop if you feel pain, numbness, tingling, dizziness, blurred or double vision, a new headache, or trouble speaking or swallowing. If it does not go away, see a doctor. If you think it is an emergency, call 911.

General exercise information, not medical advice.$t$, 3, $t$up to 5 reps, hold up to 5 sec each$t$, true, false, 'PROPOSED', $t$Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).$t$),
  ('fe644012-5750-4a06-94b8-92c1b7f56d10', true, $t$1. Lie face down on your elbows with one knee bent out to the side.
2. Place the roller under your inner thigh.
3. Roll slowly from just above the knee toward the groin.
4. Switch sides.$t$, null, $t$60-90 sec each side$t$, true, false, 'PROPOSED', null),
  ('feeade31-e963-457e-959b-55b56a83c32c', false, null, null, null, false, true, 'PROPOSED', $t$Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded (last Base dose: "60-90 sec"). Shared text unchanged; BJJ/BB unaffected.$t$);

create view public.exercises_base with (security_invoker = true) as
select e.id, e.joint_key, e.exercise_type, e.name,
  case when bc.text_override then bc.sets else e.sets end as sets,
  case when bc.text_override then bc.reps else e.reps end as reps,
  case when bc.text_override then bc.coaching_cue else e.coaching_cue end as coaching_cue,
  e.contraindications, e.video_url, e.citation, e.created_at,
  case when bc.in_base_library is false then array_remove(e.sports, 'general') else e.sports end as sports,
  coalesce(bc.text_override, false) as base_override,
  bc.review_status
from public.exercises e
left join public.exercise_base_copy bc on bc.exercise_id = e.id
where bc.removed_from_base is not true;  -- Jim #3 (Nov 30 2026 5:13 PM CT): the low back moves are not in Base at all
comment on view public.exercises_base is 'Base display text: exercises with exercise_base_copy applied, Base-removed rows left out (Nov 30 2026). Read-only.';
revoke insert, update, delete, truncate on public.exercises_base from anon, authenticated;
grant select on public.exercises_base to anon, authenticated;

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
                END, 'type', e.exercise_type, 'sets',
                CASE
                    WHEN bc.exercise_id IS NOT NULL THEN bc.sets
                    ELSE e.sets
                END, 'reps',
                CASE
                    WHEN a.is_base THEN regexp_replace(
                    CASE
                        WHEN bc.exercise_id IS NOT NULL THEN bc.reps
                        ELSE e.reps
                    END, '\s*[\u2014\u2013]\s*'::text, ', '::text, 'g'::text)
                    ELSE e.reps
                END, 'cue',
                CASE
                    WHEN a.is_base THEN regexp_replace(
                    CASE
                        WHEN bc.exercise_id IS NOT NULL THEN bc.coaching_cue
                        ELSE e.coaching_cue
                    END, '\s*[\u2014\u2013]\s*'::text, ', '::text, 'g'::text)
                    ELSE e.coaching_cue
                END) ORDER BY p.priority_rank) AS jsonb_agg
           FROM protocols p
             JOIN exercises e ON e.id = p.exercise_id
             LEFT JOIN exercise_base_copy bc ON bc.exercise_id = e.id AND bc.text_override AND a.is_base
          WHERE p.user_id = u.id AND p.assessment_id = a.id AND NOT (a.is_base AND (EXISTS ( SELECT 1
                   FROM exercise_base_copy rb
                  WHERE rb.exercise_id = p.exercise_id AND rb.removed_from_base)))) AS protocol,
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
  v_is_base boolean;
BEGIN
  SELECT * INTO a FROM public.assessments WHERE id = p_assessment_id;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'assessment_not_found');
  END IF;
  -- Nov 30 2026 Base directions: Base assessments never pick a row retired from the Base library (exercise_base_copy).
  -- Sport assessments (BJJ) keep exactly the old candidate set.
  v_is_base := lower(coalesce(a.sport, '')) = ANY (ARRAY['general', 'base']);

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
      LEFT JOIN public.exercise_base_copy bc ON bc.exercise_id = e.id
      WHERE e.sports @> ARRAY['general']::text[]
        AND NOT (v_is_base AND bc.in_base_library IS FALSE)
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

do $check$
declare n int; r int; p int; x int;
begin
  select count(*), count(*) filter (where not in_base_library), count(*) filter (where review_note is not null), count(*) filter (where removed_from_base)
    into n, r, p, x from public.exercise_base_copy;
  if n <> 121 or r <> 53 or p <> 25 or x <> 14 then
    raise exception 'exercise_base_copy counts % % % %', n, r, p, x;
  end if;
  if exists (select 1 from public.exercises_base where joint_key in ('lumbar_flex','lumbar_flexion','lumbar_ext','lumbar_extension')) then
    raise exception 'a low back move is still in exercises_base';
  end if;
  if (select count(*) from public.exercise_base_copy where text_override) <> 73 then
    raise exception 'override count';
  end if;
end $check$;
