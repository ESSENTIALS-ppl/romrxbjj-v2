-- Decision 5 Approved (Jim Scott, Dec 27, 2026, 9:52 PM ET, Sable transcript t4473u)
-- Main ROMBot injury-claim & blog/Facebook link scrub: 20 +BJJ chunks + 41 +Bodybuilding main chunks = 61 rows.
-- Source: /workspace/research/decision5-injury-scrub-20261227/decision5-rombot-replacements-v1.json (sha256 5143bc83...)
-- Sets embedding = NULL on every updated row. Post-apply runbook MUST invoke embed-knowledge to regenerate embeddings.

UPDATE public.rombot_knowledge
  SET topic = 'Hip Extension and Guard Posture',
      chunk = 'The hip flexors, particularly the iliopsoas and rectus femoris, bring the thigh toward the torso and lengthen as the hip extends. Usable hip extension helps a BJJ athlete stand tall, bridge, and move between seated guard and standing positions. Combine comfortable hip flexor mobility work with glute bridges and controlled hip escapes, keeping the pelvis steady. This is especially useful for practitioners who spend a lot of time sitting outside of training.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '8f559b04-9bd5-4183-8f05-2ac391adf7b9'::uuid AND md5(chunk) = '2e7101e3213f9fccf903fb410901f892';

UPDATE public.rombot_knowledge
  SET chunk = 'Shoulder external rotation is the outward turning of the upper arm. It contributes to the arm positions used when framing and defending kimuras, americanas, and armbar variations. Work on active shoulder external rotation within a comfortable range, keeping the shoulder blade and torso controlled. Tap early whenever a partner applies a submission.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '1076d7eb-a4f6-420f-b92b-1ff327790d30'::uuid AND md5(chunk) = '6743e1047b85b3c721c20b9124839bc0';

UPDATE public.rombot_knowledge
  SET topic = 'Side-to-Side Range Differences',
      chunk = 'Left and right joints can show different amounts of active range of motion. Comparing both sides helps a grappler see which side has less usable range for guard, frames, and transitions. Phone measurements have some margin of error, so a small difference between sides may reflect the measurement itself. Use the comparison to choose mobility work for the side with less range, and practice guard retention, hip escapes, and framing on both sides.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '96fc524a-2bda-4849-9666-2df52198da62'::uuid AND md5(chunk) = '77c18b08c8105e5dfa7a2cad91036c7c';

UPDATE public.rombot_knowledge
  SET chunk = 'Proprioceptive Neuromuscular Facilitation (PNF) stretching combines a gentle stretch with a muscle contraction and then relaxation. In a contract-relax drill, the athlete moves to a comfortable end range, gently contracts the working muscle against resistance, relaxes, and eases a little farther. It can be used for hip rotation and shoulder rotation after training. Before rolling or competing, favor active, dynamic movements that rehearse grappling positions, since longer stretching sessions can briefly reduce force output.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '89e329b1-f632-4b62-bbd8-a9988ab17b95'::uuid AND md5(chunk) = '1de7d0e41348a8380198a5942008bc76';

UPDATE public.rombot_knowledge
  SET chunk = 'Hip internal rotation is the inward turning of the thigh. It contributes to inverted guard, single-leg-X entries, and transitions from bottom positions. Practice hip rotation slowly, such as with 90/90 hip switches, and keep the movement within a range you can control. Use the measured active hip internal rotation to see how your range lines up with these positions. Learn inversions gradually with a training partner or instructor, starting from simple drills.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '3de89bff-27c6-4f56-8364-ba6b3ae3d1e8'::uuid AND md5(chunk) = '7f62b235826913afcbf6c246d06260fd';

UPDATE public.rombot_knowledge
  SET chunk = 'Shoulder flexion is raising the arm forward and overhead. It contributes to underhooks, reaching frames during guard recovery, and posting the arm during scrambles. Work on raising the arms overhead with control while keeping the ribs from flaring and the lower back from arching. If the overhead range is smaller, adjust the frame by using a shorter reach or changing the angle of the torso. Practice the same arm positions during slow positional drills.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = 'da085d13-7797-4a8d-ac81-923c2000e02a'::uuid AND md5(chunk) = '78c207166f4b3f3bf812f2dec81df8ac';

UPDATE public.rombot_knowledge
  SET topic = 'Hip and Trunk Movement for Guard Retention',
      chunk = 'Guard retention uses coordinated movement of the hips and trunk. During shrimping, framing, and recovering the hips under an advancing passer, the athlete turns the torso and moves the hips to create space. Practice slow hip escapes that combine hip flexion, upper back rotation, and a controlled return. Focus on moving smoothly through a comfortable range.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '45c1d6ff-7440-41ca-ad73-dbc7a87c05f6'::uuid AND md5(chunk) = '07384632a567161e166e6afde6c0b4fd';

UPDATE public.rombot_knowledge
  SET chunk = 'Hip flexion brings the thigh toward the torso. In closed guard and high guard, bringing the hips up the opponent''s torso helps create angles for triangle and armbar setups. The ROMRx hip flexion assessment is always the Straight-Leg Raise: lie on your back and raise one leg while keeping the knee straight. The Straight-Leg Raise range is 60 to 80 degrees. Use that Straight-Leg Raise result when describing hip flexion readiness for guard.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '5de3681f-d8a6-4301-bb4e-3f121554792b'::uuid AND md5(chunk) = '07144d84e504f73c44385a365197f9bc';

UPDATE public.rombot_knowledge
  SET chunk = 'Turning and repositioning during scrambles uses the hips together with the upper and middle back. Thoracic rotation, meaning rotation through the upper back, helps the athlete face an opponent and change direction. Practice cat-cow movements, thoracic openers, and controlled carries, then connect those movements to slow hip escapes and technical stand-ups. Keep each movement smooth and within a range you can control.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '1ccfaa2a-9a0c-47ec-b9ca-9012fb4b35ab'::uuid AND md5(chunk) = '25d43e1ce0bab1417c540512d9d5e449';

UPDATE public.rombot_knowledge
  SET topic = 'Hip Rotation and Guard Recovery',
      chunk = 'Guard recovery combines hip flexion, hip rotation, and hip extension as the athlete brings the knees and feet back between themselves and the passer. Practice 90/90 hip switches to move between inward and outward hip rotation, and add gentle hip extension work if you spend a lot of training time in seated or supine guard. Move slowly, keep the pelvis controlled, and practice on both sides.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = 'a808f78a-9276-4d1c-8059-62481d577976'::uuid AND md5(chunk) = 'c5cd96b1d171f5e7c22f9ce2aaa91934';

UPDATE public.rombot_knowledge
  SET chunk = 'Ankle dorsiflexion brings the top of the foot toward the shin. It helps the athlete lower into an athletic stance, move laterally, and shoot for takedowns while keeping the foot in contact with the mat. With less dorsiflexion, the heel may lift or the stance may need to change. Practice knee-to-wall ankle drills and controlled split squats, keeping the knee tracking in line with the toes.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '457091a8-dd01-4c52-9a59-ea9ef8fe400a'::uuid AND md5(chunk) = '41990acd37aac9686634bcb56d8d7044';

UPDATE public.rombot_knowledge
  SET chunk = 'Mobility training for BJJ can change with the training cycle. Away from competition, spend more time on gentle static stretching and contract-relax stretching to work on usable range. Closer to competition, keep the range you have and prioritize dynamic drills that combine mobility with sport-specific strength. After harder sessions, easy mobility work with relaxed breathing can help you wind down. Choose drills that match the positions you are training.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '632d7748-ce57-4327-8bb9-6b6346b5ebbc'::uuid AND md5(chunk) = '93389d75f1d800acdb1e4317a137abfe';

UPDATE public.rombot_knowledge
  SET topic = 'Warm-Up Protocol for BJJ',
      chunk = 'A structured warm-up before BJJ training gets the body moving and rehearses the positions used on the mat. Start with light movement to raise body temperature, then use active, dynamic drills through the ranges you will use. Include shrimping, bridging, hip switches, and rotational drills, and build intensity gradually. A warm-up of about 10 to 15 minutes gives time to cover these movements before rolling.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '36a9e422-3a68-4603-85e1-912a3d1ced75'::uuid AND md5(chunk) = 'dc094699373e56ea6c1f55f2b1b443a6';

UPDATE public.rombot_knowledge
  SET chunk = 'Hip external rotation turns the thigh outward. It helps the athlete open the knees, hold closed guard, and place frames with the legs when recovering guard after a passing attempt. Practice controlled hip rotation drills such as 90/90 switches and seated hip rotations, then connect them to slow guard recovery drills. ROMRx +BJJ uses the active range shown on camera, meaning the range you reach by moving yourself.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = 'f70defa7-c9da-497b-9d49-2ec5a7b0bbec'::uuid AND md5(chunk) = 'bb682c37464fde1856bbf2632b4b755c';

UPDATE public.rombot_knowledge
  SET topic = 'Knee, Shoulder, and Elbow Demands in BJJ',
      chunk = 'BJJ positions place different demands on the knees, shoulders, and elbows. The knees bend and turn as you play guard, pass, and stand up. The shoulders and elbows work together for frames, underhooks, grips, and posts. Practice these movements with control on both sides, and use your active range of motion to see how it lines up with the positions you train. Tap early whenever a partner applies a submission.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = 'e0ee771d-472c-4e52-8f2d-caaa28cb8e7e'::uuid AND md5(chunk) = '063e1e560c4f5bef6c156ba48b40ef0e';

UPDATE public.rombot_knowledge
  SET chunk = 'Ankle dorsiflexion brings the top of the foot toward the shin. It helps set and hold the De La Riva hook and other foot-on-hip open guard positions. If the foot does not sit comfortably, adjust the angle of the hip and knee or switch to another open guard connection. Include active ankle mobility drills in BJJ warm-ups and practice placing the hook on both sides.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '0bb6e156-e2c4-4b6b-9196-89f4840ce83e'::uuid AND md5(chunk) = 'a432cb53a2904bfa75501b36e261c717';

UPDATE public.rombot_knowledge
  SET chunk = 'Thoracic rotation is rotation through the upper and middle back. It contributes to hip escapes, shrimping, and bridging in BJJ. Turning the upper body and moving the hips in a coordinated way helps create space and change angles under an opponent. Practice side-lying open books and slow hip escapes, then add controlled bridges. Keep the movement smooth and work both sides.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '4d228a6a-7ffd-40cf-9b24-a9a568ff5fb3'::uuid AND md5(chunk) = '3732595f00a3eaf5f8ca6e7ee9afd3a8';

UPDATE public.rombot_knowledge
  SET topic = 'Mobility and Consistent BJJ Training',
      chunk = 'Regular mobility work gives BJJ athletes a chance to practice the ranges used in guard, escapes, and standing positions. Pair short mobility sessions with technical training, and focus on the joints and positions you use most. Compare your own active range over time using the same test setup. Choose drills you enjoy and can repeat consistently alongside your time on the mat.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '72df0521-18ac-4c91-bda8-b7f985a5b237'::uuid AND md5(chunk) = '84fe707a138fb381f81657cc21e525f1';

UPDATE public.rombot_knowledge
  SET chunk = 'Hip abduction moves the leg out to the side. It contributes to butterfly guard, X-guard, and De La Riva hooks by helping the athlete place the legs wide and maintain contact with the opponent. Practice controlled side-lying leg raises, lateral lunges, and butterfly guard drills. If a wide position feels awkward, adjust your hip angle or use another guard connection while you work on that range.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = '9d4a46ad-7d1a-4401-ad69-5fb5e360ebf4'::uuid AND md5(chunk) = '32db3a0be874b3fe97cc354a6f511489';

UPDATE public.rombot_knowledge
  SET chunk = 'The RAMP protocol (Raise, Activate, Mobilize, Potentiate) is a framework for structuring BJJ warm-ups. Raise uses light cardio to increase heart rate and body temperature. Activate engages muscles such as the glutes and rotator cuff. Mobilize moves through sport-relevant ranges with drills such as hip circles and thoracic rotations. Potentiate uses sport-specific movements at gradually increasing intensity. A RAMP warm-up takes about 12 to 15 minutes and works for both gi and no-gi BJJ training.',
      source_citation = 'ROMRx +BJJ educational guidance on mobility and position readiness',
      embedding = NULL
  WHERE id = 'cb3c55a5-dc1e-4391-b1dc-157d6e42a1ed'::uuid AND md5(chunk) = 'd93d222f73f39f700a61e87ea817eedc';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: ROM Hierarchy for Back - Top 5 Limiters',
      chunk = 'Ranked by how severely the limitation restricts **hypertrophic stimulus**:[^7][^8][^9]

| Rank | ROM Limiter | Joint / Movement | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------------|------------------------|
| **1** | **Shoulder Flexion (Overhead)** | Glenohumeral joint | **Critical** - limits how far overhead the arm travels in the stretched position of pulldowns and pullovers; the lat cannot reach full length without ~150-180deg shoulder flexion[^7][^10][^11] | Lat Pulldown, Pull-Up, Pullover, Straight-Arm Pulldown |
| **2** | **Scapular Protraction** | Scapulothoracic joint | **High** - blocking protraction at the bottom of rows stops the lat, rhomboid, and mid-trap from entering their full lengthened position; losing up to 30-40% of total ROM[^4][^5][^12] | All Row Variations, Chest-Supported Row, Cable Row |
| **3** | **Hip Flexion / Hip Hinge Mobility** | Hip joint + hamstrings | **High** - limits the torso angle on bent-over rows and RDL-pattern exercises; insufficient hip flexion forces lumbar rounding as a compensation, shifting load off back and to spinal erectors[^13][^14] | Barbell Row, Dumbbell Row, T-Bar Row, Good Mornings |
| **4** | **Thoracic Extension** | T-spine (T4-T10) | **Medium-High** - rounded thoracic spine stops full scapular retraction at peak contraction and compresses the lat stretch position; directly limits mid-trap and rhomboid activation at end range[^15][^16] | All Row Variations, Barbell Row, Machine Row |
| **5** | **Elbow Flexion / Forearm Supination** | Elbow joint | **Low-Medium** - less forearm supination shortens the biceps contribution, forcing forearm into a mechanical disadvantage and reducing the ability to complete full elbow ROM; affects peak contraction on close-grip work[^17][^18] | Close-Grip Pulldown, Underhand Row, Chin-Up |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = '66626af2-def3-4c9f-a225-a1db4fcc2a74'::uuid AND md5(chunk) = '65e7c80f59171e900acecb561dd92d43';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Key Science Notes',
      chunk = '**Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^2][^4][^1]

- ⚠️ **Lat Pulldown / Pull-Up (arms not reaching full overhead extension):** If shoulder flexion limits the arm from traveling past 120deg, the lat never reaches its fully lengthened position - the primary driver of LML hypertrophy for vertical pulls[^34][^7]
- ⚠️ **All Row Variations (scapulae locked in retraction):** Blocking full scapular protraction at the bottom of every row removes the loaded stretch from the mid-back musculature; Mike Israetel explicitly cues "round your full back" at the bottom of cable rows to ensure this stretch[^5][^12]
- ⚠️ **Straight-Arm Cable Pulldown (stops at 90deg shoulder flexion):** The critical loaded stretch occurs between 90-150deg of shoulder flexion; truncating to 90deg converts this into a partial movement with minimal hypertrophy advantage over a contracted-position exercise[^9][^7]
- ⚠️ **Chest-Supported Row (scapulae locked in retraction):** Research confirms that allowing scapular protraction in the stretched position enhances mechanical tension and hypertrophy potential - locking the scapula eliminates this[^4][^28]
- ⚠️ **Single-Arm DB Row (shoulder not protracted at bottom):** Failure to let the shoulder drop and protract at the bottom position eliminates the full lat length advantage that distinguishes this exercise from machine alternatives[^26][^27]

**Lengthened Partials Application:** For all High-SFR back exercises, after full-ROM failure, finish with **bottom-half partials in the stretched position** (arms extended, scapulae protracted) - consistent with evidence supporting superior hypertrophy from lengthened vs. shortened partial sets.[^1][^2]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = '88760847-7419-4b40-91df-9c2dbb0aaa4f'::uuid AND md5(chunk) = '86f95bdf3acab43ace994816451c3d54';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Back

Back training combines rows, pulldowns, pull-ups, and pullovers. Let the shoulder blades move forward at the start of a row and draw them back as you pull. For pulldowns and pullovers, use the overhead range you can control, and keep the torso steady.

Published studies (original reference numbers retained):

1. Wolf et al., 2026. Does longer-muscle length resistance training cause greater longitudinal growth in humans? A systematic review. Sports Medicine and Health Science. PMID 41646176.
8. PubMed PMID 24462394, 2014. Differential activation of parts of the latissimus dorsi with various isometric shoulder exercises. Journal of Electromyography and Kinesiology.',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = 'edc12cca-ec2c-4166-ab8a-6179f075eb6a'::uuid AND md5(chunk) = '13d205c5df7e352add8c583d746521f2';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Biceps

Biceps curls use elbow flexion and forearm supination. Incline curls place the upper arm behind the torso, preacher curls place it in front, and hammer curls use a neutral grip. Keep the upper arm steady and control both the lifting and lowering phases.

Published studies (original reference numbers retained):

2. PubMed PMID 39809454, 2025. Distinct muscle growth and strength adaptations after preacher and incline biceps curls. International Journal of Sports Medicine.
11. PubMed PMID 21813298, 2012. Anatomic and biomechanical analysis of the short and long head components of the distal biceps tendon. Journal of Shoulder and Elbow Surgery.',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = 'c9c2cbd7-bc9c-4f5c-a01e-6d7b65bcb366'::uuid AND md5(chunk) = '695aef3eecc00b5979e562a07524acb1';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: ROM Hierarchy for Biceps - Top 5 Limiters',
      chunk = 'Ranked by severity of impact on **hypertrophic stimulus**:

| Rank | ROM Limiter | Joint / Movement | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------------|------------------------|
| **1** | **Shoulder (Glenohumeral) Position - Extension vs. Flexion** | Glenohumeral joint | **Critical** - the biceps is bi-articular; shoulder extension (arm behind body) *lengthens* the long head at the shoulder, producing the greatest loaded stretch. Shoulder flexion (elbow forward/up) *shortens* the long head at the shoulder, reducing tension during the key stretched position[^3][^8][^7][^9]. The distinction between facing-away (lengthened) and facing-toward (shortened) cable curls captures this entirely | Bayesian Cable Curl, Incline Curl, Preacher Curl, Spider Curl, Concentration Curl |
| **2** | **Elbow Flexion Range (Full Extension → Full Flexion)** | Humeroulnar joint | **High** - evidence shows training the 0-50deg of elbow flexion (bottom range, arm nearly straight) produces *triple* the distal hypertrophy vs. training the 80-130deg range (top, nearly flexed)[^7]; cutting the bottom range (not fully extending the elbow at the start) removes the most stimulus-dense portion of the ROM | All curl variations; most pronounced in Bayesian Curl, Incline Curl, Preacher Curl |
| **3** | **Forearm Supination** | Radioulnar joint | **High** - the biceps is a powerful supinator; full supination (pinky side of hand rotates outward) at the peak of the curl maximizes biceps peak contraction; neutral (hammer) grip eliminates supination and shifts load from biceps to brachialis[^10][^11][^12]. Partial supination throughout = partial biceps peak contraction | All DB curls; especially concentration curl, incline curl, preacher curl |
| **4** | **Elbow Position (Forward Drift During Curl)** | Glenohumeral joint (secondary) | **Medium-High** - when the elbow drifts forward (anterior) of the body during a curl, the shoulder begins to flex, which *shortens* the biceps long head at the shoulder; this is the mechanism by which "cheating" reduces the lengthened stimulus. Elbows must stay at or behind the body for maximum long-head tension[^8][^7][^9] | Standing Curl, Cable Curl, Bayesian Curl, Incline Curl |
| **5** | **Wrist Neutral / Radial Deviation** | Radiocarpal joint | **Low-Medium** - excessive wrist extension or radial deviation under load reduces the ability to supinate fully; also can shorten the usable ROM. An angled EZ bar lets the wrists sit in a partially turned position; a fully straight bar uses full supination[^3][^5][^13] | Barbell Curl (straight bar), EZ Bar Curl, Reverse Curl |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = 'e6c98fab-0705-4687-bbc9-248f3253e95a'::uuid AND md5(chunk) = '998ab5728a845452f98664cceeb2c9ba';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Barbell Curl (Standard)** | Barbell | Biceps Brachii (both heads) | Brachialis, Brachioradialis | High | Elbow flexion ROM + wrist supination; elbows at sides[^5][^7] | Elbow at full extension (~0deg), arms at sides - long head stretched at shoulder | Elbow at full flexion (~145deg), wrists supinated, biceps fully contracted | **Medium-High (B-Tier)** | ① Full ROM - complete elbow extension at start; ② Keep elbows locked at sides (no elbow drift forward); ③ Supinate wrists (turn pinkies out) at top[^5][^9] | ⚠️ Elbows drifting forward as bar rises - converts to front raise / shortens long head at shoulder; also: partial reps (stopping short of full extension) removes bottom-range lengthened stimulus[^7] |
| **EZ Bar Curl** | Barbell (EZ) | Biceps Brachii (both heads) | Brachialis, Brachioradialis | High | Elbow flexion ROM; semi-supinated grip reduces wrist supination vs. straight bar[^3][^5] | Elbow at full extension (~0deg) | Elbow at full flexion (~145deg) | **High (A-Tier)** | ① Semi-supinated grip gives the wrist a more angled position than a straight bar; ② Full extension at bottom; ③ Control eccentric - don''t let bar drop[^3][^5] | Partial ROM at bottom - not fully extending elbows; also less supination than straight bar reduces biceps peak contraction ⚠️[^5] |
| **Close-Grip Barbell Curl** | Barbell | Biceps Long Head (bias) | Brachialis, Biceps Short Head | High | Elbow flexion ROM + shoulder position; narrow grip biases long head[^9][^12] | Full elbow extension, hands ~6-8" apart | Full elbow flexion (~145deg), long head emphasized | **Medium-High (B-Tier)** | ① Grip inside shoulder width; ② Elbows stay at sides - not drifting forward; ③ Full extension at start[^9][^12] | Elbows drifting forward under the bar - defeats the long-head bias by shortening at the shoulder ⚠️[^9] |
| **Drag Curl (Barbell)** | Barbell | Biceps Long Head (bias) | Biceps Short Head, Brachialis | High | Elbow flexion + shoulder extension; bar stays close to torso throughout, keeping elbows behind body[^5][^9][^12] | Bar at hip level, elbows behind body - long head maximally stretched at shoulder | Bar at upper chest, elbows behind body - maximum long head contraction | **Medium-High (C-Tier per Nippard)** | ① Bar drags up torso surface - maintains elbow-behind-body position; ② Less shoulder ROM reduces long head length change; ③ More effective as a finisher than primary builder[^5][^9] | Bar drifting away from body - elbows swing forward, converting this to a standard curl and removing the long-head-bias mechanism ⚠️[^9] |
| **Reverse Curl (Barbell)** | Barbell | Brachialis, Brachioradialis | Biceps Brachii (reduced) | High | Elbow flexion ROM; pronated grip eliminates biceps supination function[^13][^10][^14] | Full elbow extension, pronated (palms down) grip | Full elbow flexion, pronated throughout | **Medium (B-Tier for Brachialis)** | ① Palms face down throughout; ② Wrist stays neutral (no curling wrist to cheat weight up); ③ Full ROM critical - brachialis responds well to complete elbow flexion[^13][^10] | ⚠️ Wrist extending/flexing to help raise weight - removes brachialis focus and adds wrist movement from the forearm flexors; also: partial ROM at bottom skips brachialis lengthened position[^13]...',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = 'ff1ab79c-ee33-43fe-9b7d-97578a0cb61b'::uuid AND md5(chunk) = '85b106f8c5532f16fc66fc4ea7b1e747';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Calves

Straight-knee calf raises train the gastrocnemius and soleus. Bent-knee calf raises place more emphasis on the soleus because the gastrocnemius is shortened at the knee. Place the ball of the foot on the platform and control the lowering and rising phases.

Published studies (original reference numbers retained):

1. PubMed PMID 37015016, 2023. Greater Gastrocnemius Muscle Hypertrophy After Partial Range of Motion Training Performed at Long Muscle Lengths. Journal of Strength and Conditioning Research.
5. PubMed PMID 38156065, 2023. Triceps surae muscle hypertrophy is greater after standing versus seated calf-raise training. Frontiers in Physiology.
15. Bizet et al., 2025. Eight weeks of eccentric training at long-muscle length increases fascicle length independently of adaptations in passive mechanical properties. Journal of Applied Physiology. PMID 40048648.',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '23571c1b-c4d9-4608-8d0a-ea562241d74c'::uuid AND md5(chunk) = 'e63765194002e34d656c67905027b05e';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: ROM Hierarchy for Calves - Top 5 Limiters',
      chunk = 'Ranked by severity of impact on **hypertrophic stimulus**:

| Rank | ROM Limiter | Joint / Movement | Muscle Affected | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------|----------------------|------------------------|
| **1** | **Ankle Dorsiflexion (Heel Drop Depth at Stretch)** | Talocrural joint (ankle) | Gastrocnemius, Soleus | **Critical** - the stretch position is the highest-stimulus zone for calf growth; every degree of dorsiflexion below neutral that can be achieved under load represents MORE loaded gastrocnemius length; performing calf raises on flat ground (no heel drop below neutral) removes the entire bottom stretch ROM and reduces gastrocnemius hypertrophy dramatically[^1][^9][^10][^8] | All calf raises performed on flat ground (no step/platform) |
| **2** | **Knee Flexion (Bi-articular Gastrocnemius Lengthening)** | Tibiofemoral joint | Gastrocnemius (bi-articular) | **Critical** - the gastrocnemius crosses the knee; when the knee is straight (extended), the gastrocnemius is lengthened at the knee AND must produce force across both joints; when the knee bends, the gastrocnemius shortens at the knee and its contribution drops dramatically; this is the mechanism explaining 12.4% vs. 1.7% lateral gastrocnemius growth from standing vs. seated calf raises[^2][^4][^5] | Seated leg press toe press, seated calf raise machine, any bent-knee calf raise |
| **3** | **Hip Flexion (Donkey Position)** | Coxofemoral joint | Gastrocnemius (Long Head of gastrocnemius origin) | **High** - the gastrocnemius originates on the posterior femoral condyles; hip hinging forward (donkey calf raise position) places slight additional stretch on the gastrocnemius origin above the knee, marginally increasing total gastrocnemius length vs. standing upright; this is the mechanical basis for the donkey calf raise''s reputation as a superior gastrocnemius builder[^11][^12][^13] | Donkey Calf Raise, Machine Donkey Calf Raise, Bent-Over Calf Raise |
| **4** | **Achilles Tendon Flexibility / Plantar Flexion Stiffness** | Ankle + Achilles complex | Gastrocnemius, Soleus | **Medium-High** - less calf/Achilles flexibility restricts both the depth of the stretch (reduced dorsiflexion range) AND the height of the plantarflexion (reduced peak contraction); this limits hypertrophic stimulus at BOTH ends of the calf raise ROM[^14][^15][^10] | All calf raise variations; progressive dorsiflexion mobility work directly increases the productive ROM window |
| **5** | **Ball-of-Foot Contact Area (Platform Width/Angle)** | Foot mechanics | Gastrocnemius, Soleus | **Medium** - the amount of foot surface on the platform affects stability and how deep the heel can drop; too much foot on the platform (heel past the edge) stops adequate dorsiflexion; too little foot (toes only) creates instability and limits plantarflexion height; optimal = just the ball of foot on the edge[^10][^11] | All standing calf raise variations on step/platform |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '7afdc8e4-fde6-441e-b4f1-ae7e2eb73624'::uuid AND md5(chunk) = '621dae8e679c79e98423fd309ad61226';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Exercise Library - Barbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Barbell Standing Calf Raise (On Step)** | Barbell | Gastrocnemius, Soleus | Spinal Erectors (load bearing) | High | Ankle dorsiflexion + spinal load; bar on back limits how much spinal load is tolerable at pure calf focus[^10] | Heel dropped below step, bar on traps, knee straight | Heel at full plantarflexion height | **Medium-High (B-Tier)** | ① Use a squat rack - rack pins can hold the bar if you need to end the set; ② Stand on plates or step inside rack; ③ Balance limitation makes this less practical than machine for calf focus[^10] | Performing on flat ground (no step) - removes all dorsiflexion depth; also: balance limitation causes early rep termination before ROM limit is hit ⚠️[^10] |
| **Seated Barbell Calf Raise (Knee-Bent, On Step)** | Barbell | Soleus (primary), Gastrocnemius (minimal) | Tibialis Posterior | Medium-High | Ankle dorsiflexion + balance; bar on quads requires towel or pad; knee at ~90deg ensures soleus isolation[^2][^4] | Heel dropped below step, knee at 90deg, bar on quad | Heel at maximum plantarflexion, knee stays bent | **Medium (B-Tier)** | ① Towel or pad on quads for bar comfort; ② Feet on plates or step for ROM; ③ Knee stays at 90deg throughout[^2][^4] | Knee extending during rep - reduces soleus isolation by re-engaging gastrocnemius; not using a step removes heel drop depth ⚠️[^4] |
| **Barbell Donkey Calf Raise (Weighted, Bent Over)** | Barbell | Gastrocnemius (hip-flexed stretch bonus) | Soleus | High | Ankle dorsiflexion + hip flexion + balance; bar can be loaded on hip/low back or partner sits on hips (traditional)[^11][^12] | Heel dropped below platform, torso hinged ~90deg, bar on hips | Heel at full plantarflexion, torso hinged throughout | **High (A-Tier)** | ① Hip hinge to ~90deg onto support (bench/rack); ② Load at hips via belt or barbell pad; ③ Full heel drop at bottom[^11][^12] | Not maintaining hip hinge (torso coming upright) - removes the unique gastrocnemius-origin stretch mechanism of donkey position ⚠️[^12] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = 'c8ae669e-593f-4817-8612-76faa00fe273'::uuid AND md5(chunk) = '14b4ad182f4b1e62a4648021d58cb25f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: ROM Hierarchy for Chest - Top 5 Limiters',
      chunk = 'Ranked by how severely the limitation restricts **hypertrophic stimulus**:[^6][^7][^8]

| Rank | ROM Limiter | Joint / Movement | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------------|------------------------|
| **1** | **Shoulder Horizontal Abduction** | Glenohumeral joint | **Critical** - directly limits depth of loaded pec stretch; the #1 hypertrophy bottleneck for all chest work[^7][^9] | DB Fly, DB Press, Pec Deck, Cable Fly |
| **2** | **Shoulder External Rotation** | Glenohumeral joint | **High** - insufficient ER locks out the incline pressing groove, forcing anterior delt compensation; blocks clavicular head recruitment[^10][^11] | Incline Press, Low-to-High Cable Fly |
| **3** | **Thoracic Extension** | T-spine (T4-T8) | **High** - rounded T-spine stops full scapular retraction and reduces pec "pre-stretch" depth in all supine pressing[^12][^13] | All bench variants, Dips |
| **4** | **Shoulder Flexion** | Glenohumeral joint | **Medium** - limits overhead range; restricts costal head recruitment in dips and pullover variations[^14][^15] | Dips, Pullovers, Landmine Press |
| **5** | **Elbow / Wrist Position** | Elbow joint | **Low-Medium** - excessive elbow flare shortens pec arc; ulnar deviation shifts load to wrist/shoulder[^16][^17] | Barbell Press, Push-Ups, Machine Press |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '0c10ae1a-3c75-495c-aee9-e7805f0aecb1'::uuid AND md5(chunk) = 'b6058b41f375303f026f668bc5960d69';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Machine Chest Press (Converging)** | Machine | Pec Major (Sternal) | Triceps, Ant. Deltoid | Medium-High | Shoulder horizontal abduction - machine cam/path may limit full eccentric stretch[^18][^34] | Handles at chest level, elbows behind torso in machine groove (~100deg horiz. abd.) | Arms fully extended, handles meet in converging arc | **High (S-Tier)** | ① Adjust seat so handles align with mid-chest; ② Full eccentric - elbows behind torso; ③ Descending resistance machines preferred[^10][^18][^22] | Seat too high changes the arm angle and shifts tension away from the chest at the bottom; not reaching full eccentric depth removes loaded stretch ⚠️[^18] |
| **Pec Deck / Machine Fly** | Machine | Pec Major (Sternal/Mid) | Ant. Deltoid (minimal), Biceps (minimal) | High | Shoulder horizontal abduction - machine guides full arc; internal shoulder rotation can limit start[^35][^36] | Pads/handles at or behind torso (~110-120deg horizontal abduction) | Pads/handles together at midline or past | **High (S-Tier)** | ① Seat height: handles at chest level; ② Full ROM - let arms travel as far back as machine allows; ③ Pause 1 sec in stretched position[^35][^36][^37] | Seat too low shifts load to upper traps; not completing full arc cuts bottom-end loaded stretch ⚠️[^36] |
| **Incline Machine Chest Press** | Machine | Pec Major (Clavicular) | Ant. Deltoid, Triceps | Medium-High | Shoulder external rotation + horizontal abduction (machine-guided)[^19][^20] | Handles at upper-chest height with elbows behind torso at ~30-45deg incline | Arms extended on incline path | **High** | ① Adjust incline to 30-45deg; ② Full eccentric to elbows behind torso; ③ Drive handles up and together[^20][^38] | Partial eccentric shortens the bottom range and reduces the loaded-stretch benefit ⚠️[^6] |
| **Smith Machine Bench Press (Flat)** | Machine | Pec Major (Sternal) | Triceps, Ant. Deltoid | Medium | Shoulder horizontal abduction - fixed bar path restricts natural arc[^34][^39] | Bar to chest (~90-100deg horiz. abd.) - less natural than free barbell | Arms extended, bar locked in Smith path | **High** | ① Adjust foot placement to alter bar path; ② Touch chest with controlled eccentric; ③ Scapula retracted throughout[^34][^39] | Fixed bar path may require foot/stance adjustments - failure to do so changes the shoulder angle and the path of the bar at the bottom ⚠️[^34] |
| **Smith Machine Incline Press** | Machine | Pec Major (Clavicular) | Ant. Deltoid, Triceps | Medium | Fixed bar path + shoulder external rotation[^23][^22] | Bar to upper chest at 30-45deg incline | Arms extended on incline Smith path | **High** | ① Same adjustments as flat Smith; ② Position bench so bar path aligns with upper chest; ③ Full eccentric to bar on chest[^23][^22] | Bench angle misaligned with Smith bar path creates shoulder shear - always set up alignment before loading ⚠️ |
| **Cable Press-Around Machine** | Machine | Pec Major (Sternal + all fibers) | Serratus, Ant. Deltoid | High | Shoulder horizontal adduction - requires moving through full crossbody arc[^40][^22] | Arms wide in start position (~120deg horizontal abduction) | Arms adducted past midline and "wrapped around" body | **High (A-Tier)** | ① Unique arc targets fibers missed by standard press path; ② Keep arms soft-be...',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '4c7fe0a7-94e6-4f12-898d-f06cc99d7f9e'::uuid AND md5(chunk) = '7252ea5bb1d830ad7ab3e6bfbb8ebc33';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Key Science Notes',
      chunk = '**Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^5][^6]

- ⚠️ **Barbell Bench Press (bounce/short ROM):** Removing bottom 20deg cuts the loaded stretch - the region with highest mechanical tension and mTOR signaling[^7][^8]
- ⚠️ **Pec Deck / Cable Fly (half-arc):** Stopping before full horizontal abduction (arms behind body plane) eliminates the peak stretch stimulus; studies show bottom-position partials produce ~3x more hypertrophy than top-position partials[^5]
- ⚠️ **Dip (upright torso):** Removes costal head from the movement entirely; forward lean is non-negotiable for chest stimulus[^41][^17]
- ⚠️ **Cable Crossover (stop at midline):** The terminal adduction phase (midline → opposite shoulder) is where the pec reaches peak contraction - truncating this halves the contraction ROM[^29][^24]
- ⚠️ **Incline Press > 45deg:** Shifts from clavicular head to anterior deltoid; reduces pec stimulus by an estimated 40-60%[^19][^21]

**Lengthened Partials Application:** For all high-SFR exercises, after full-ROM failure, finish with bottom-half partials (lengthened partials) - evidence supports superior hypertrophy from lengthened vs. shortened partial sets.[^43][^1][^6][^5]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '874f509b-3f60-45d7-bfd0-be9ad45b5b17'::uuid AND md5(chunk) = '0bf37398aa4143bbf3d8909c632d466d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Chest

Chest training combines flat and incline presses, push-ups, dips, and flys. Bench angle and arm path change how the work is shared across the chest, front shoulders, and triceps. Use a controlled range and choose a setup that keeps the chest working through the rep.

Published studies (original reference numbers retained):

6. Androulakis Korakakis et al., 2023. Optimizing Resistance Training Technique to Maximize Muscle Hypertrophy: A Narrative Review. Journal of Functional Morphology and Kinesiology. PMID 38249086.',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = 'cde39bbc-1105-4ec4-b6e8-b98fb66847d3'::uuid AND md5(chunk) = '10e2f9dde07278b96b7307022a304094';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Key Science Notes',
      chunk = '**The Anti-Extension Principle for Core Hypertrophy:**\[^2\]\[^7\]\[^1\]

Ab wheel rollouts, barbell rollouts, and dragon flags train the RA in a *lengthened* position under maximal tension - exactly what the LML hypertrophy research prescribes. These exercises may be superior to spinal flexion exercises for RA proximal hypertrophy specifically, because the RA must produce maximum force against hip extension (gravity) while fully extended. The stretch position here is not a passive stretch but an active high-tension lengthened position - the ideal stimulus condition per Milo Wolf''s framework.\[^22\]\[^23\]

**⚠️ Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**

- ⚠️ **Cable Crunch with Hip Hinge:** The single most common cable crunch error directly eliminates RA spinal flexion and converts the exercise to hip flexion (a hip flexor exercise); 100% of the stimulus is lost when this occurs\[^3\]\[^5\]  
- ⚠️ **Hanging Leg Raise Without Posterior Pelvic Tilt:** Without posterior pelvic tilt, the pelvis stays in anterior tilt throughout and the hip flexors (psoas, iliacus, rectus femoris) do 95% of the work; the lower RA never actually shortens; this is the mechanism behind people feeling hanging leg raises "only in the hip flexors"\[^6\]\[^9\]  
- ⚠️ **Ab Wheel Rollout with Lumbar Hyperextension:** The moment the lower back arches, the RA loses anti-extension tension and the exercise becomes a loaded spinal extension - shifting the work toward the lower back and removing the RA stimulus simultaneously; reduce ROM until neutral lumbar can be maintained at full rollout\[^20\]\[^7\]\[^2\]  
- ⚠️ **Decline Sit-Up Starting at Neutral (Not Full Extension):** The decline bench''s entire hypertrophy advantage over flat floor sit-ups is the lengthened stretch position below horizontal; starting reps from the neutral (seated) position removes this advantage completely\[^16\]\[^6\]  
- ⚠️ **Woodchop with Bent Arms / Hip Rotation:** Bending the arms converts the woodchop to a lat pulldown/row; rotating from the hips instead of the thoracic spine converts it to a hip-dominant rotation - both errors remove oblique spinal rotation stimulus\[^9\]\[^12\]  
- ⚠️ **Neck-Bob Crunches:** Pulling the neck instead of curling the spine produces zero rectus abdominis stimulus; the cervical spine moves, the thoracic and lumbar spines remain static - the RA never shortens meaningfully\[^5\]\[^3\]

**Programming Framework - Four-Category Core Approach:**\[^6\]\[^9\]\[^1\]\[^3\]

1. **Upper RA (spinal flexion):** Cable crunch, machine crunch, decline weighted sit-up - full spinal flexion under load  
2. **Lower RA / Hip Flexion:** Hanging leg raise, captain''s chair, V-up - hip flexion with posterior pelvic tilt  
3. **Obliques (rotation):** Cable woodchop, oblique cable crunch, bicycle crunch - rotational and lateral flexion  
4. **RA Lengthened Anti-Extension:** Ab wheel rollout, barbell rollout, dragon flag - maximum RA stretch under tension

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = 'bd7e1df9-0f39-4f64-bc0b-1df8556ff53d'::uuid AND md5(chunk) = '67c7ee8e31ec5067a51d789d00d656c1';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Core

Core training includes trunk flexion, such as cable crunches, and holding the trunk steady against movement, such as ab wheel rollouts and Pallof presses. Cable chops add controlled rotation or resistance to rotation. Move through a range you can control without swinging the weight.',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = 'dbe6f78c-3e5b-4959-b8eb-9032455b0804'::uuid AND md5(chunk) = '57508041276457bffe1d85d72f14e180';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Exercise Library - Barbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| **Barbell Rollout (Ab Wheel Equivalent)** | Barbell | Rectus Abdominis (anti-extension), External Obliques | Lats, Serratus Anterior | High | Shoulder flexion \+ thoracic extension - arms must travel overhead; lumbar must stay neutral throughout\[^1\]\[^2\]\[^7\]\[^8\] | Arms fully extended overhead, body near-horizontal - RA at maximum anti-extension stretch | Arms at 90deg overhead, body in plank start position - RA in shortened anti-extension | **High (S-Tier - Best Anti-Extension Ab Exercise)** | ① Start on knees; ② Extend arms as far as possible while maintaining neutral lumbar (posterior pelvic tilt throughout); ③ Progress distance over time - do NOT sacrifice lumbar neutral for more range\[^1\]\[^2\]\[^7\] | ⚠️ Lumbar hyperextension at full rollout - the spine arches instead of staying neutral; this shifts load to erectors and REMOVES the RA anti-extension tension that is the exercise''s entire stimulus\[^2\]\[^7\] |
| **Weighted Decline Sit-Up (Barbell / Plate)** | Barbell | Rectus Abdominis, Hip Flexors | External Obliques | High | Spinal flexion \+ decline angle; plate held overhead increases lever arm and RA demand\[^6\]\[^16\] | Torso fully extended on decline bench - RA at maximum loaded stretch | Torso fully upright, plate overhead or at chest | **High (A-Tier)** | ① Full extension at bottom; ② Progressive overload: start with plate on chest, progress to overhead; ③ Control eccentric - slow stretch\[^6\]\[^16\] | ⚠️ Plate at chest (not overhead) reduces lever arm - overhead position dramatically increases RA loading for same weight\[^6\] |
| **Good Morning (Spinal Flexion Variation - Light Load)** | Barbell | Erector Spinae, Glutes (primary), Hamstrings | Rectus Abdominis (stabilizer) | High | Hamstring flexibility \+ spinal neutral - this is primarily a posterior chain compound\[^17\]\[^18\] | Hip fully hinged, torso near parallel - erectors and hamstrings at full stretch | Full standing hip extension - erectors shortened | **Low for Core (D-Tier)** | ① Not a primary ab exercise; ② Erectors respond to anti-flexion demand, not spinal flexion; ③ Better back extension movements exist for erector hypertrophy\[^17\] | Over-flexing the lumbar under load - shifts the movement from a controlled hip hinge to spinal flexion ⚠️\[^17\] |

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = 'f0658234-c1c6-48e0-8f60-d011910ef7ea'::uuid AND md5(chunk) = '8558b8ae5a4ec6c720083fdf85de8318';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: ROM Hierarchy for Forearms - Top 5 Limiters',
      chunk = '| Rank | ROM Limiter | Joint / Movement | Muscle Affected | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------|----------------------|------------------------|
| **1** | **Wrist Flexion Range (Full Fingertip Extension at Bottom)** | Radiocarpal/wrist joint | Flexor Carpi Radialis, Flexor Carpi Ulnaris, FDS, FDP | **Critical** - the full wrist flexion ROM starts with fingers *open/extended* (bar in fingertips), then closes the fingers and curls the wrist to full flexion; cutting this short by starting with a closed fist removes the finger flexor portion and at least 30-40deg of loaded wrist ROM; RP explicitly notes: "It''s easy to make tiny cuts to ROM when wrist curling, and you can seem to hit lots of PRs in a row by making such cuts - but you''re not maximizing hypertrophy"[^1][^2][^4] | Barbell Wrist Curl, DB Wrist Curl, Cable Wrist Curl, Behind-the-Back Wrist Curl |
| **2** | **Wrist Extension Range at the Top of Curl (Loaded Stretch)** | Radiocarpal/wrist joint | Wrist Flexors (lengthened stretch position) | **High** - the bottom of the wrist curl (wrist in extension / dropped position) represents the lengthened position for the flexors; gravity provides NO resistance at this position during bench wrist curls, making it the most under-loaded part of the ROM; cable wrist curls resolve this by maintaining tension at the stretch; this is the #1 mechanical deficiency of gravity-based forearm curls[^2] | DB Bench Wrist Curl, Barbell Bench Wrist Curl - both partially resolved by cable variations |
| **3** | **Elbow Flexion Position (Brachioradialis Mechanical Advantage)** | Elbow (humeroulnar) joint + forearm rotation | Brachioradialis | **High** - the brachioradialis is monoarticular and its line of pull is mechanically optimal when the forearm is in the neutral-to-pronated range; supinated grip reduces brachioradialis contribution significantly; fully extended elbow (arm hanging straight) reduces the brachioradialis''s moment arm; elbow at 90deg with neutral grip = peak brachioradialis activation[^2][^5][^6] | Hammer Curl, Reverse Curl, Cable Rope Curl - elbow must be brought through full 0deg-130deg for full stimulus |
| **4** | **Forearm Rotation (Pronation / Supination Full Arc)** | Proximal and distal radioulnar joints | Pronator Teres, Supinator | **Medium-High** - these muscles are primarily trained through forearm rotation; less pronation/supination ROM reduces the stretch-to-contraction arc that produces hypertrophic tension; most common in stiff-wristed lifters who only train elbow flexion[^7][^8][^9][^10] | Dumbbell Pronation/Supination, Wrist Roller (full rotation), Sledgehammer Pronation |
| **5** | **Wrist Extension Range (for Extensor Hypertrophy)** | Radiocarpal/wrist joint | Extensor Carpi Radialis/Ulnaris, Extensor Digitorum | **Medium** - the wrist extensors are trained with reverse wrist curls; their stretch position is wrist fully flexed (dropped), which is opposite to the flexors; less wrist extension range caps the peak contraction of the extensors; the extensors usually have enough flexibility, and the end of comfortable wrist extension often sets the end of the rep[^2][^11][^4] | Reverse Wrist Curl (Barbell/DB/Cable), Wrist Extension over Bench |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = 'd2658a86-5b23-4faa-b8ea-166fce995f6e'::uuid AND md5(chunk) = '9cffe5b4daa40325e9ef305f0a08e1fa';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: SFR Quick Reference - Forearms Ranked by Hypertrophy Priority - Brachioradialis',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best** | Cable Hammer Curl (Rope) | High | Constant tension + neutral grip; Nippard/Israetel consensus best brachioradialis exercise[^2][^14] |
| **S** | Dumbbell Hammer Curl | High | Simple, heavy, progressive; Nippard S-Tier[^14][^4][^15] |
| **A** | Barbell Reverse Curl (EZ Bar) | High | Heavy brachioradialis load; angled wrist position with EZ bar[^2][^5] |
| **A** | Cable Reverse Curl | High | Constant tension at full arm extension[^2][^5] |
| **A** | Machine Hammer/Neutral Curl | High | Cam advantage; stability for isolation[^2][^12] |
| **B** | Dumbbell Reverse Curl | High | Slightly less load than barbell; good alternative[^2][^5] |
| **C** | Farmer''s Carry | Low | Grip strength only; isometric = suboptimal hypertrophy[^2] |
| **C** | Dead Hang | Low | Grip endurance; isometric = suboptimal hypertrophy[^2] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '025d9592-8235-4c9a-9553-c61d7a77a13b'::uuid AND md5(chunk) = '0c492c0554c6a2af26f58ca048ed374d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Dead Hang (Pull-Up Bar)** | Bodyweight | Finger Flexors (FDP, FDS), Wrist Flexors (isometric) | Brachioradialis, Lats | Low (isometric) | Grip endurance - no wrist ROM; isometric under bodyweight; adds overhead shoulder position compared with farmer carry[^2][^19] | N/A - isometric hang | N/A - isometric | **Low (C-Tier for Hypertrophy, A-Tier for Grip Endurance)** | ① Full dead hang - shoulders not shrugged; ② Add weight for progressive overload; ③ Use for grip endurance and overhead shoulder position, not as a primary forearm mass builder[^2][^19] | ⚠️ Dead hang as primary forearm hypertrophy tool - same isometric limitation as farmer carry; Israetel''s explicit note: dynamic training grows muscles, isometrics do not[^2] |
| **Towel Pull-Up** | Bodyweight | Finger Flexors, Wrist Flexors, Brachioradialis | Lats, Biceps | Medium | Grip width and friction - towels require constant dynamic grip adjustment throughout the pull; elbow flexion ROM same as pull-up[^4] | Hanging - finger flexors and wrist under constant towel-resistance load | Top of pull-up - elbows fully flexed | **Medium (B-Tier)** | ① Towels draped over pull-up bar; ② Full hang at bottom; ③ Forearms the limiting factor - use chalk; control eccentric[^4] | Arms not fully extended at bottom - forearm loaded portion is compressed ⚠️[^4] |
| **Resistance Band Wrist Curl** | Bodyweight | Wrist Flexors (FCR, FCU) | FDS | High | Wrist flexion - band provides increasing resistance toward peak contraction (progressive resistance = peaks at contraction, low at stretch - opposite of what cable solves)[^13] | Wrist fully extended, band under foot - band provides minimal tension at stretch | Wrist fully flexed - band at maximum tension | **Medium (B-Tier)** | ① Band under foot; ② Full wrist drop at bottom; ③ Functional substitute when cable unavailable[^13] | Not fully dropping wrist at bottom ⚠️[^13] |
| **Resistance Band Reverse Wrist Curl** | Bodyweight | Wrist Extensors (ECR, ECU, ED) | Pronator Teres | High | Wrist extension - band resistance profile same limitation as flexor version[^13][^11] | Wrist fully flexed - extensors at stretch | Wrist fully extended | **Medium (B-Tier)** | ① Band under foot, pronated grip; ② Full wrist drop; ③ Substitute when machine unavailable[^13][^11] | Not reaching full drop ⚠️[^13] |
| **Plate Pinch (Index+Thumb or Full-Hand)** | Bodyweight | Pinch Flexors (Finger Flexors + Adductor Pollicis + FPL) | FDP, FDS | Low (isometric) | Pinch grip endurance - static hold; different from power grip; useful for digit flexor specialization[^4] | N/A - isometric | N/A - isometric | **Low (C-Tier for Hypertrophy, B-Tier for Pinch Strength)** | ① Two plates face-together (smooth sides out); ② Hold as long as possible; ③ Progress from 2x10 lb to 2x25 lb plates[^4] | Using full-hand grip instead of pinch - converts from digit-isolation to standard farmer carry ⚠️[^4] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '50b71fd0-5354-449b-9b9d-2601d6719ad9'::uuid AND md5(chunk) = '0f358804d592c6434a8ad4dce08e298b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Exercise Library - Barbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Barbell Standing Wrist Curl (Behind-the-Back)** | Barbell | Wrist Flexors (FCR, FCU, FDS) | Pronator Teres | High | Wrist flexion - standing position with bar behind hips allows more ROM than bench variation; fingers can fully open at bottom[^1][^13][^4] | Bar in fingertips, wrist fully extended - flexors at maximum stretch | Wrist fully flexed, fingers curled firmly around bar | **High (S-Tier per RP Strength)** | ① Bar behind hips, arms at sides; ② Let bar roll to fingertips at bottom (full extension); ③ Curl fingers first, then wrist - full contraction at top[^1][^13] | ⚠️ Not letting bar roll to fingertips - removes the finger-closing portion of the movement and reduces ROM by ~40%; most common wrist curl form error[^1][^13] |
| **Barbell Bench Wrist Curl (Forearms on Bench, Overhang)** | Barbell | Wrist Flexors (FCR, FCU) | FDS, Pronator Teres | High | Wrist flexion - forearms resting on bench; known limitation: gravity provides zero tension at the stretched (fully extended wrist) position[^2][^4] | Wrist dropped fully off bench edge - partial stretch (gravity provides no tension here) | Wrist fully flexed, fingers curled | **Medium-High (B-Tier)** | ① Wrists off bench edge; ② Fingers open at bottom (even if gravity doesn''t load it); ③ Full wrist flexion at top with brief hold[^1][^2] | ⚠️ Wrists not hanging over bench edge - entire lengthened position is removed; gravity cannot load the wrist drop; cable preferred for this reason[^2] |
| **Barbell Reverse Wrist Curl (Forearms on Bench, Pronated)** | Barbell | Wrist Extensors (ECR, ECU, ED) | Pronator Teres | High | Wrist extension - forearms pronated on bench; extensors have less insufficiency issue than flexors in this position[^2][^11] | Wrist dropped toward floor (full wrist flexion) - extensors at full length | Wrist raised (full wrist extension), knuckles up | **High (A-Tier)** | ① Forearms fully supported on bench, wrists over edge; ② Full wrist drop at bottom; ③ Raise knuckles to full extension - hold briefly[^2][^11] | Not reaching full wrist drop - partial stretch reduces extensor loading ⚠️[^2][^11] |
| **Barbell Reverse Curl** | Barbell | Brachioradialis, Brachialis, Wrist Extensors | Biceps Brachii (suppressed) | High | Elbow flexion 0-130deg + pronated forearm - EZ bar allows a more angled wrist position than a straight bar[^2][^5][^4] | Arms fully extended, pronated grip - brachioradialis at full length | Elbow fully flexed, wrists straight | **High (A-Tier)** | ① Pronated grip - stay pronated throughout; ② Straight wrist (no wrist curl cheat); ③ Full arm extension at bottom for complete brachioradialis stretch[^2][^5] | ⚠️ Wrists flexing at top - reduces brachioradialis peak contraction and shifts load to flexors; EZ bar allows a more angled wrist position[^2][^5] |
| **Barbell Isometric Hold (Towel Grip Variation)** | Barbell | Finger Flexors (FDP, FDS), Grip/Intrinsic Hand Muscles | Brachioradialis, Wrist Flexors | Low (isometric) | Grip endurance - no dynamic ROM; dynamic training is superior for hypertrophy; useful for grip strength only[^2][^4] | N/A - isometric | N/A - isometric | **Low (C-Tier for Hypertrophy)** | ① Towels wrapped around bar add grip challenge; ② 30-45 sec holds; ③ Not a hypertrophy priority - use for gr...',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '54bd966d-65e0-43f9-ac6a-ab48dc84d10d'::uuid AND md5(chunk) = '204d1cc65984af8ee26dad5e64b4edb4';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Key Science Notes',
      chunk = '**The Cable vs. Gravity Problem - Why Most Wrist Curls Underperform:**[^2]

Israetel (RP Strength) identifies this as the central mechanical deficiency in forearm training: when performing wrist curls with free weights on a bench, gravity provides no resistance at the fully dropped (stretched) wrist position. This means the exercise is loaded only through the mid-range to peak contraction - a "shortened partial" profile. The cable wrist curl (low pulley, back to cable, arm at side) resolves this by pulling the hand downward and backward, maintaining resistance at the fully extended wrist. This makes the cable variation *mechanically superior to any gravity-based wrist curl* at any weight, not just as a convenience substitute. The analogy in this series is the seated leg curl (trained at hip-flexed position) vs. prone leg curl - the resistance profile matters as much as the exercise choice.

**Three Separate Training Approaches:**[^3][^1][^2]

The most common forearm programming error: grouping all forearm muscles as one muscle group, training only brachioradialis (hammer curls from arm training), and leaving flexors and extensors completely untrained. Israetel''s RP framework prescribes:
- **Wrist Flexors:** 3-6 sets/week → scale to 8-24 sets/week MAV; best trained after pull/bicep work (warm-up benefit)
- **Wrist Extensors:** 5-10 sets/week → scale to 8-24 sets/week MAV; can be done any time, any day
- **Brachioradialis:** Often already at MEV from compound pulling; add 2-3 sets of hammer/reverse curls per session for hypertrophy focus

**⚠️ Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^4][^1][^2]

- ⚠️ **Wrist Curl Starting With Closed Fist:** Beginning reps with the DB/bar in the palm (fist closed) instead of in the fingertips removes 30-40% of the wrist flexion ROM; the fingertip → palm portion is where the finger flexors fire and where the early wrist extension is loaded; this directly reduces FDS/FDP stimulus and shortens the total flexor ROM[^13][^1][^4]
- ⚠️ **Hammer Curl With Wrist Supination at Top:** Supinating the wrist at the peak of a hammer curl converts the exercise from a brachioradialis-dominant movement to a biceps-dominant movement; the brachioradialis is mechanically disadvantaged in supination; the neutral grip throughout is the entire mechanism[^12][^2]
- ⚠️ **Isometric Holds as Primary Forearm Training (Farmer Carry, Dead Hang):** These produce grip strength via neural adaptation and connective tissue toughening but negligible myofibrillar hypertrophy; Israetel (RP): "isometric training, like merely holding on to a barbell, is suboptimal for hypertrophy"; the forearms need dynamic ROM with progressive overload[^2]
- ⚠️ **Barbell Bench Wrist Curl Without Fingertip Rollout:** If the wrist never drops fully and the bar stays in the palm, the loaded ROM is only the top ~60% of wrist flexion - the loaded stretch position is entirely absent due to gravity[^1][^2]
- ⚠️ **Wrist Roller With Arms Fully Extended:** Arms fully extended forward loads the anterior deltoid as the limiting factor before the forearms are adequately challenged; arms at or near 90deg elbow flexion keeps delts sub-maximal and forearms as the primary limiter[^4][^2]

**Programming Summary - The Three-Category Approach:**[^15][^3][^1][^2]
1. **Wrist Flexors:** Cable wrist curl or behind-the-back barbell wrist curl - 3-6 sets per session, 10-20 reps; train after pulling work for warm wrist joints
2. **Wrist Extensors:** Rever...',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '85374c94-3881-4bc3-b4a2-bfcc9f6fd05c'::uuid AND md5(chunk) = 'f4942608f7592ad95b9b400c5f30159c';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Forearms

Forearm training can include wrist flexion, wrist extension, forearm rotation, and grip work. Wrist curls emphasize the wrist flexors, reverse wrist curls emphasize the wrist extensors, and hammer curls emphasize the brachioradialis. Keep the movement controlled and separate wrist motion from elbow motion.

Published studies (original reference numbers retained):

7. Fukunaga et al., 2023. Flexor-Pronator Mass Training Exercises Selectively Activate Forearm Musculature. International Journal of Sports Physical Therapy. PMID 36793573.',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = 'ff37f2bc-3720-4cd0-8baa-5144a27701ad'::uuid AND md5(chunk) = '005e71b31720f03e01dcfdc8c9bca705';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Romanian Deadlift (RDL)** | Barbell | Biceps Femoris LH, Semitendinosus, Semimembranosus, Glute Max | Spinal Erectors, Adductor Magnus | High | Hamstring flexibility + neutral lumbar spine[^9][^10] | Hips fully hinged, bar at mid-shin, neutral spine - hamstring stretched from hip to knee | Standing lockout, full hip extension, glutes contracted | **High (A-Tier)** | ① Push hips back - not down; ② Bar traces down thighs to mid-shin; ③ Stop at the point of lumbar rounding - that IS your ROM[^9][^10] | ⚠️ Lumbar rounds before reaching full hamstring stretch - signals hamstring flexibility is the ROM limiter; depth is capped, not chosen; increases with consistent hamstring stretching[^9] |
| **Stiff-Leg Deadlift (SLDL)** | Barbell | Biceps Femoris LH, Semitendinosus, Semimembranosus | Spinal Erectors, Glute Max | High | Hamstring flexibility - stricter knee position than RDL increases hamstring demand[^1][^10] | Bar to floor (for flexible lifters), hips fully hinged, knees nearly locked | Standing lockout, full hip extension | **High (A-Tier)** | ① Less knee bend than RDL (stiffer = more hamstring demand); ② Full descent to floor if flexibility allows; ③ Same lumbar cue as RDL[^1][^10] | ⚠️ Same lumbar compensation as RDL but more acute - stiffer knee magnifies the impact of less hamstring flexibility on depth[^10] |
| **Barbell Good Morning** | Barbell | Biceps Femoris LH, Semitendinosus, Spinal Erectors | Glute Max, Adductor Magnus | High | Hamstring flexibility + thoracic extension; bar on back increases torque at hip compared to RDL[^1][^14] | Torso near parallel to floor, hips fully hinged, knees slightly bent | Upright, full hip extension | **Medium-High** | ① Bar on upper traps, not neck; ② Hip hinge to parallel (or hamstring ROM limit); ③ Brace hard - higher erector demand than RDL[^1][^14] | Excessive lumbar flexion at the end of hamstring range - end the hinge before the lower back starts to round; ROM strictly dictated by hamstring flexibility ⚠️[^14] |
| **Barbell Hip Thrust** | Barbell | Gluteus Maximus | Glute Med/Min, Hamstrings (minimal), Quads | Medium | Hip extension ROM + anterior pelvic tilt at top; bar weight limits loaded stretch depth[^2][^6][^8] | Hips dropped toward floor, ~90deg hip flexion (loaded stretch of glute max) | Full hip extension - hips parallel to floor, pelvis posteriorly tilted, glutes squeezed | **High (B-Tier per Nippard, but Strong Evidence for Glute Growth)** | ① Bench edge at upper back / shoulder blade level; ② Drive hips to full extension - PAUSE 1-2 sec at top; ③ Posterior pelvic tilt at peak - tuck pelvis under[^2][^6][^8] | ⚠️ Not achieving full hip extension / not posteriorly tilting pelvis at top - glute peak contraction requires pelvic control, not just hip height; also: sitting too far from bench removes the full range of hip flexion at bottom[^2][^8] |
| **Barbell Back Squat (Glute Focus)** | Barbell | Gluteus Maximus, Adductor Magnus | Vasti, Hamstrings (minimal), Spinal Erectors | High | Ankle dorsiflexion + knee flexion depth; deep squat gives a deeper glute stretch[^15][^6] | Hips well below parallel (120-140deg knee flexion) - maximum glute stretch at depth | Standing lockout, hips extended, glutes squeezed | **High (A-...',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '3a0d94d0-b9c6-4950-8e40-6179c21acf7e'::uuid AND md5(chunk) = '07e18b04151037ed5ad007d950243d14';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: ROM Hierarchy for Hamstrings & Glutes - Top 5 Limiters',
      chunk = 'Ranked by severity of impact on **hypertrophic stimulus**:

| Rank | ROM Limiter | Joint / Movement | Muscle Affected | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------|----------------------|------------------------|
| **1** | **Hamstring Flexibility (Hip Flexion at Extended Knee)** | Coxofemoral joint + knee | Biceps Femoris Long Head, Semitendinosus, Semimembranosus | **Critical** - stiff hamstrings directly cap how far the hip can hinge with a neutral spine; every inch of lost RDL depth is a direct reduction in the lengthened loaded stretch for the bi-articular hamstrings[^9][^10] | RDL, Stiff-Leg Deadlift, Good Morning, Nordic Curl, 45deg Back Extension |
| **2** | **Hip Flexion (Seated / Hip-Flexed Knee Curl Position)** | Coxofemoral joint | Biceps Femoris Long Head, Semitendinosus, Semimembranosus | **Critical** - hip flexion during knee curls places the bi-articular hamstrings at their longest position; seated (hip-flexed) leg curls produce **14.1% vs. 9.3% total hamstring hypertrophy** compared to prone (hip-extended) variants[^11][^4][^5] | Seated Leg Curl, Nordic Curl |
| **3** | **Hip Extension ROM (Glute-Specific)** | Coxofemoral joint | Gluteus Maximus, Gluteus Medius | **High** - the glute is lengthened at deep hip flexion (bottom of squat or lunge) and contracted at full hip extension; less hip extension from hip flexor stiffness stops full glute contraction in hip thrusts and reduces the pelvic tilt range needed for deep glute stretch in squats/lunges[^2][^12] | Hip Thrust, Barbell Squat, Bulgarian Split Squat, Cable Kickback |
| **4** | **Knee Flexion Depth** | Tibiofemoral joint | Hamstrings (knee-flexion component), Gastrocnemius | **Medium-High** - limits the peak contraction range of all knee-flexion-based hamstring exercises; inadequate knee flexion stops the hamstring from reaching full contractile ROM in leg curls[^1][^13] | Leg Curl (all variants), Nordic Curl, GHD Curl |
| **5** | **Anterior Pelvic Tilt / Lumbar Neutral Spine** | Lumbar spine + pelvis | Gluteus Maximus (stretch position), Hamstrings | **Medium** - posterior pelvic tilt under load (butt wink, lumbar rounding on RDL) both signals the end of productive range AND shifts load to spinal erectors, actively reducing the hamstring/glute stimulus[^9][^10] | RDL, Stiff-Leg Deadlift, Good Morning, Bulgarian Split Squat |

***',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '74528b64-88db-42db-a6aa-63c898c9f99d'::uuid AND md5(chunk) = '98e45181559d6c66dc6f36c87dd4264a';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Hamstrings & Glutes

Hamstring training combines hip hinges, such as Romanian deadlifts, with knee flexion, such as leg curls. Seated leg curls place the hips in flexion, which lengthens the hamstrings at the hip. Hip thrusts, glute bridges, and squats train the glutes through hip extension. Hinge only as far as you can while keeping the torso controlled.

Published studies (original reference numbers retained):

6. Plotkin et al. Hip thrust and back squat training elicit similar gluteus muscle hypertrophy and transfer similarly to the deadlift. PMC10349977.
11. Maeo et al., 2021. Greater Hamstrings Muscle Hypertrophy but Similar Damage Protection after Training at Long versus Short Muscle Lengths. Medicine and Science in Sports and Exercise. PMID 33009197.
12. Krause Neto et al., 2025. The impact of resistance training on gluteus maximus hypertrophy: a systematic review and meta-analysis. Frontiers in Physiology. DOI 10.3389/fphys.2025.1542334.',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '764eba9b-2656-4039-92f5-fcb368158f93'::uuid AND md5(chunk) = '6850af5aa6bbcf21c2a491ad4d5d0dda';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Key Science Notes',
      chunk = '**Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^2][^4][^1]

- ⚠️ **Seated Leg Curl (Upright Position):** The seated leg curl''s entire hypertrophy advantage over the prone variant comes from the hip-flexed position lengthening the bi-articular hamstrings; reclining the backrest is NOT optional - it is the mechanism. Upright seated position negates ~30% of the lengthened-position advantage[^11][^4][^5]
- ⚠️ **RDL Depth Bounded by Hamstring Flexibility:** Unlike most exercises where partial ROM is a technique error, the RDL''s productive ROM is *mechanically capped* by hamstring flexibility. Forcing depth beyond a neutral spine shifts movement to the lower back and reduces the hamstring stimulus. The prescription is: improve hamstring flexibility over time to progressively increase ROM[^9][^10]
- ⚠️ **Hip Thrust Not Reaching Full Hip Extension + Posterior Pelvic Tilt:** Simply raising the hips parallel to the floor is not peak contraction for the glute max; the pelvis must also *posteriorly tilt* (tucked under) at the top to fully shorten the muscle. Missing this position reduces peak contraction quality significantly[^8][^2]
- ⚠️ **Nordic Hamstring Curl with Hip Flexion:** Any hip flexion during the Nordic descent immediately shortens the bi-articular hamstrings at the hip - directly reducing the eccentric lengthened stimulus that makes this exercise uniquely effective[^27][^1]
- ⚠️ **Hip Thrusts for Hamstrings:** Research definitively shows hip thrusts (and squats, lunges, leg press) produce **no meaningful hamstring hypertrophy**. Hamstring programs relying solely on hip hinge/thrust patterns systematically undertrain the hamstrings. Dedicated knee-flexion exercises (seated leg curl, Nordic, GHD curl) are non-negotiable for hamstring development[^14][^1]

**The Central Programming Insight:** Complete posterior chain development requires four exercise categories, each targeting a distinct ROM profile:[^29][^1][^2]
1. **Hip hinge / lengthened hamstring work** - RDL, good morning, SLDL (hamstrings at full hip flexion + extended knee)
2. **Hip-flexed knee curl work** - Seated leg curl, Nordic (hamstrings at both joints under load)
3. **Hip extension / glute max work** - Hip thrust, machine hip thrust, 45deg back extension (glute from full stretch to full contraction)
4. **Abduction / upper glute work** - Machine hip abduction, cable hip abduction (glute med/min isolation)

---',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = 'f509bef6-b346-4f34-9238-a641df96d657'::uuid AND md5(chunk) = 'f037b552fe47408b2951741447c4abfa';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Key Science Notes',
      chunk = '**Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^31][^2][^11]

- ⚠️ **Leg Extension (Upright / 90deg Hip Position):** The rectus femoris is bi-articular; with hips at 90deg flexion, the RF is already shortened at the hip, meaning the lengthened knee position provides far less total muscle stretch. 2024 research shows a 40deg hip flexion position produces up to **15.8% RF hypertrophy vs. 10.9%** for upright - purely from the added hip extension component lengthening the RF further[^2][^3][^1]
- ⚠️ **Any Squat Stopping at Parallel:** The vasti''s most lengthened position is at >90deg knee flexion; stopping at 90deg removes the entire bottom ROM where mechanical tension is highest and mTOR signaling is strongest; going from parallel to ass-to-grass dramatically increases quad hypertrophy stimulus[^11][^10][^8]
- ⚠️ **Hack Squat / Leg Press with Feet Too High:** Every centimeter of foot elevation on the platform reduces the achievable knee flexion angle and shifts load from quads to glutes/hamstrings - directly reducing quad-specific lengthened stimulus[^25][^15]
- ⚠️ **Reverse Nordic Curl with Hip Flexion:** The moment the hips flex backward during the lean, the rectus femoris is shortened at the hip - removing the bi-articular stretch that provides the unique RF hypertrophy stimulus; the hips must stay locked forward throughout[^28][^30]
- ⚠️ **Rectus Femoris Gap in Squat/Leg Press Programs:** Research confirms squats and leg presses produce **+1.1% rectus femoris volume vs. +13.2% from leg extensions** (a 12x difference); any quad program without dedicated single-joint knee extension work is systematically undertraining the RF - a direct ROM-based hypertrophy gap[^4][^6]

**The Central Insight for Quad LML Training:** The two functional classes of quad muscles require completely different exercises. The vasti need *deep knee flexion under load* (hack squats, pendulum squats, leg press). The rectus femoris needs *simultaneous knee flexion AND hip extension* - isolated by leg extensions, reverse Nordics, and sissy squats. Programs addressing both classes produce superior quad development.[^6][^10][^4]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = '6386a5e9-c3b7-41b5-aa3c-3054a87d8f66'::uuid AND md5(chunk) = '32faa9868b98755abd05e8d007ddbd97';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Exercise Library - Cable Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Cable Squat (Low Cable, Belt or Handle)** | Cable | Vasti, Rectus Femoris | Glutes, Core | High | Ankle dorsiflexion + knee flexion; cable angle provides constant tension[^22][^10] | Hips below parallel, cable at hip/waist level, deep knee flexion | Standing, full extension, cable tension maintained | **Medium-High** | ① Cable attachment at low pulley to belt or handles held at chest; ② Full depth - same cues as goblet squat; ③ Lean slightly away from pulley for vertical shin[^10] | Partial depth negates the only advantage (constant tension) over barbell squat ⚠️[^10] |
| **Cable Leg Extension (Ankle Attachment)** | Cable | Rectus Femoris, Vasti | Hip Flexors (stabilizer) | High | Knee extension ROM + hip position; cable provides constant tension unlike dumbbell[^4][^10] | Knee fully flexed (~90deg+), hip in neutral or slightly extended | Knee fully extended, quad fully contracted | **High (A-Tier)** | ① Standing or seated (seated with hip extended = rectus femoris bias); ② Full knee flexion at start; ③ Slow eccentric back to full stretch position[^4][^10] | ⚠️ Cable at high tension only in shortened (extended knee) position if band-like resistance profile - ensure angle keeps tension in flexed knee position[^23] |
| **Cable Pull-Through (Squat Variation)** | Cable | Vasti, Glutes | Hamstrings, Core | High | Hip flexion + knee flexion; hip hinge variation with quad component[^15][^10] | Hip hinge, knees bent, cable at low pulley between legs | Full standing, hip and knee extension | **Medium** | ① Low pulley; ② Hip hinge back - not just knee bend; ③ Drive through heels, extend hips and knees simultaneously[^10] | Performing it as a pure hip hinge with minimal knee bend - removes quad recruitment from the movement ⚠️ |
| **Single-Leg Cable Squat (Pistol-Assisted)** | Cable | Vasti, Rectus Femoris | Glutes, Core | High | Ankle dorsiflexion + single-leg balance; cable reduces balance demand[^10] | Single-leg deep knee flexion (hip below parallel) | Full single-leg extension | **High (A-Tier)** | ① Cable provides counterbalance - allows deeper depth; ② Free leg extended in front; ③ Drive heel down and forward to use the available ankle ROM[^10] | ⚠️ Insufficient depth (parallel only) removes the lengthened quad position - defeats the purpose of the advanced unilateral movement[^10] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = '8f8a8ad2-06dc-4295-b575-d7de25e59b00'::uuid AND md5(chunk) = '015d9c31daac267de6a5c2f88755a18f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **High Bar Back Squat** | Barbell | Vastus Lateralis, Vastus Medialis, Vastus Intermedius | Glutes, Adductors, Rectus Femoris (minor) | High | Ankle dorsiflexion + knee flexion depth; hip flexion for torso position[^8][^10] | Hips below parallel (~120-140deg knee flexion); thighs past parallel to floor | Standing, knees at full extension, hips locked out | **High (A-Tier)** | ① Heels elevated 1-2 cm (plates or heel raised shoes) if ankle mobility limits depth; ② Knees track over toes - push them forward; ③ Descend until hips pass parallel[^8][^10] | ⚠️ Butt wink / depth cutoff: stopping at parallel removes the deepest 20-30deg of knee flexion - the most lengthened quad position; much less vasti growth[^8][^10] |
| **Low Bar Back Squat** | Barbell | Glutes, Vasti (less quad-dominant) | Hamstrings, Adductors, Rectus Femoris | High | Ankle dorsiflexion + forward lean from low bar position limits quad recruitment[^8][^10] | Hip crease at or below parallel | Standing lockout | **Medium (B-Tier for Quads)** | ① Low bar = more hip-dominant; ② Intentionally less quad-focused than high bar; ③ Use when quad volume is coming from isolation exercises[^8][^5] | ⚠️ Excessive forward lean (inherent to low bar) further reduces quad-to-glute stimulus ratio; not ideal as primary quad builder[^5][^7] |
| **Front Squat** | Barbell | Vastus Lateralis, Vastus Medialis, Vastus Intermedius, Rectus Femoris | Upper Back, Core | High | Ankle dorsiflexion + thoracic extension (upright torso)[^8][^9] | Hips below parallel (~130deg+ knee flexion) with upright torso | Full standing lockout, bar in rack position | **High (A-Tier)** | ① Elbows high throughout; ② Heel elevation fixes almost all depth issues; ③ Upright torso - brace before descending[^8][^10] | Forward lean (thoracic or hip limitation) causes bar dump forward - immediately ends the set below full depth ⚠️[^8] |
| **Zercher Squat** | Barbell | Vasti, Rectus Femoris | Glutes, Biceps, Core | High | Ankle dorsiflexion + thoracic extension - similar demands to front squat[^8][^10] | Hip crease below parallel, elbows in elbow crease position | Full standing extension | **Medium-High** | ① Bar in elbow crease forces upright torso (front squat-like mechanics); ② Good ankle mobility needed for depth; ③ Slower learning curve than other variations[^8] | Torso caving forward when the elbows cannot hold the front rack position - shortens depth prematurely ⚠️ |
| **Barbell Lunge (Walking / Stationary)** | Barbell | Vasti, Rectus Femoris | Glutes, Hamstrings | High | Hip flexion + knee flexion; stride length determines quad vs. glute bias[^16][^17] | Front knee at ~90deg, back knee near floor (~130deg front knee flexion) | Standing, full hip extension, front leg lockout | **Medium-High** | ① Keep front shin vertical - don''t let knee shoot past toe excessively; ② Upright torso biases quads; ③ Full descent - back knee near floor[^16][^17] | ⚠️ Stride too long removes forward knee travel - minimizes quad involvement and shifts to glute/hip extension dominant pattern[^16] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'b897e26f-3d06-4ab1-b75b-3ddc675b3432'::uuid AND md5(chunk) = '34d019c5470c8392a52a04d71a34d663';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Bodyweight Squat (Full Depth)** | Bodyweight | Vasti, Rectus Femoris | Glutes, Adductors | High | Ankle dorsiflexion + knee flexion - same limitations as barbell, without load[^8][^10] | Hip below parallel, deep knee flexion (~130deg+) | Standing, full extension | **Low (C-Tier - no load)** | ① Full depth always; ② Heels stay down; ③ Use as warm-up or mobility drill - not primary hypertrophy tool[^8] | ⚠️ Not achieving full depth despite no external load - confirms ankle or hip flexion limitation that carries over to all loaded variations[^8] |
| **Reverse Nordic Curl** | Bodyweight | Rectus Femoris (primary) | Vastus Medialis (secondary) | High | Knee flexion depth + hip extension - hip must stay extended throughout (hips cannot flex backward)[^28][^29][^30] | Kneeling position, body leaning fully back, knee at maximum flexion (~130deg+), hip in full extension | Upright kneeling, knee fully extended - rectus femoris shortened at knee | **High (A-Tier)** | ① Hips locked forward throughout (no sitting back); ② Lean back as far as controllable; ③ Slow controlled eccentric - use a band for assistance or place a bench in front for beginners[^28][^29][^30] | ⚠️ Hips dropping back as body descends - immediately shortens rectus femoris at the hip, removing the bi-articular stretch that is the entire hypertrophy purpose of this exercise[^28][^30] |
| **Sissy Squat (Bodyweight)** | Bodyweight | Rectus Femoris, Vastus Medialis | Hip Flexors | High | Knee flexion + hip extension maintained simultaneously; balance limits load progression[^20][^21] | Full knee flexion (~140deg+), body fully reclined, hips in full extension | Upright position, knees extended, hips through | **High (A-Tier)** | ① Hold a support (rack) initially; ② Hips must NOT flex backward - maintain full hip extension; ③ Deepest ROM possible with control[^20][^21] | Same as dumbbell sissy squat: hips flexing back removes the bi-articular stretch on rectus femoris - converts to a partial squat rather than a true quad isolation ⚠️[^20] |
| **Wall Sit (Isometric)** | Bodyweight | Vasti (isometric) | Glutes | Low-Medium | Knee flexion angle - 90deg isometric is mid-range training; deeper angles increase quad demand[^10] | Held at ~90deg knee flexion (or deeper for more quad demand) | Static hold at chosen angle | **Low (C-Tier)** | ① For lengthened-position benefit: hold at 100-120deg knee flexion, not 90deg; ② Timer-based progression; ③ Best used for metabolite-driven fatigue sets[^10] | Holding at 90deg instead of deeper angles - keeps quad in mid-range; no loaded stretch benefit for hypertrophy ⚠️ |
| **Jump Squat** | Bodyweight | Vasti, Rectus Femoris | Glutes, Calves | Medium-High | Knee flexion + explosive concentric; power-focused, not hypertrophy-optimal[^10] | Quarter-to-half squat at takeoff | Full extension at takeoff / peak jump height | **Low (D-Tier for Hypertrophy)** | ① Drop to quarter-squat and explode; ② Land softly with knee tracking over toe; ③ Better used for power/athletic performance, not hypertrophy[^10] | ⚠️ Full-depth jump squat is a power exercise with minimal hypertrophy advantage; better replaced by weighted quad-focused variations[^10] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'daa079c0-fb6a-4cf2-9275-f4d7e1d31815'::uuid AND md5(chunk) = '68dea534bea7adfa893c2e5b881c0b3f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: ROM Hierarchy for Quads - Top 5 Limiters',
      chunk = 'Ranked by how severely the limitation restricts **hypertrophic stimulus**:[^8][^9][^10]

| Rank | ROM Limiter | Joint / Movement | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------------|------------------------|
| **1** | **Knee Flexion (Depth)** | Tibiofemoral joint | **Critical** - quadriceps reach their fully lengthened position only at deep knee flexion (~130-145deg+); every degree of restricted knee flexion directly shortens the quad''s loaded stretch range and reduces hypertrophic stimulus[^11][^8][^10] | All Squats, Hack Squat, Leg Press, Sissy Squat, Bulgarian Split Squat |
| **2** | **Ankle Dorsiflexion** | Talocrural joint | **High** - restricted dorsiflexion limits forward tibial travel and stops the knee from tracking over the toe at depth; directly truncates achievable knee flexion, forcing the lifter to reduce squat depth or adopt excessive forward trunk lean[^12][^9][^13][^14] | Back Squat, Front Squat, Hack Squat, Goblet Squat, Leg Press |
| **3** | **Hip Flexion** | Coxofemoral joint | **High** - affects rectus femoris length specifically (bi-articular); the rectus femoris is lengthened when the hip is *extended*; a less hip flexion ROM forces an upright torso squat pattern that biases the vasti but shortens the rectus femoris[^1][^2][^4] | Leg Extension (hip angle), Bulgarian Split Squat, Reverse Nordic, Sissy Squat |
| **4** | **Thoracic Extension / Hip Hinge** | T-spine + hip | **Medium** - limits upright torso maintenance in front squats and goblet squats; rounded posture at depth causes early squat termination and reduces total knee flexion achieved[^8][^9] | Front Squat, Goblet Squat, Hack Squat, Zercher Squat |
| **5** | **Hip Adductor / Groin Flexibility** | Hip joint | **Low-Medium** - limits squat stance width; forces a narrower stance that can restrict depth or shift load from quads to hip extensors; affects sumo-style leg press and wide-stance squat variations[^8][^15] | Wide Stance Squat, Sumo Leg Press, Bulgarian Split Squat |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'fd251af0-b107-45a9-8b9b-148fb310808d'::uuid AND md5(chunk) = '3f8a093d1a9cc03c616c86a023716e12';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Quads

Quad training combines squats, lunges, leg presses, and leg extensions. Ankle dorsiflexion affects how far the shin can move forward in a squat, and a heel wedge can help the lifter keep a more upright torso. Changing the backrest angle on a leg extension changes the position of the hip and the length of the rectus femoris.

Published studies (original reference numbers retained):

1. Larsen et al., 2024. The effects of hip flexion angle on quadriceps femoris muscle hypertrophy in the leg extension exercise. Journal of Sports Sciences. DOI 10.1080/02640414.2024.2444713.
8. Straub et al., 2024. A Biomechanical Review of the Squat Exercise: Implications for Clinical Practice. International Journal of Sports Physical Therapy. PMID 38576836.',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'fe98c7cf-5838-4df8-90e8-7ca44fb138c0'::uuid AND md5(chunk) = '8e3d4d9cdf0d531147711dc62a88e221';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Key Science Notes',
      chunk = '**Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**[^39][^5][^8]

- ⚠️ **Dumbbell Lateral Raise (arm returns to side):** The lateral delt reaches its most stretched and mechanically loaded position at arm-at-side (~0deg abduction), but the dumbbell has **zero tension** at this position; research confirms this is why cable laterals with raised pulley position produce superior lateral delt hypertrophy by keeping tension through the stretched position[^6][^1][^39]
- ⚠️ **Any Overhead Press Stopped at 90deg (Partial):** Stopping at eye/forehead level rather than descending to shoulder level eliminates the most lengthened anterior/lateral delt position - the bottom of the ROM provides the most mechanical tension and mTOR stimulus[^19][^11]
- ⚠️ **Rear Delt Fly with 90deg Elbow Flare (not 45deg):** The posterior delt has its greatest moment arm in the 45-60deg abduction zone (not 90deg); exercises locking arms at 90deg are biomechanically sub-optimal for posterior delt and preferentially load the rhomboids and mid-traps instead[^13]
- ⚠️ **Upright Row Above 90deg Shoulder Abduction:** The lateral delt is adequately loaded up to 90deg abduction; above that, the movement mechanically shifts toward upper trap dominance, actively removing lateral delt from the movement[^16][^17]
- ⚠️ **Reverse Pec Deck Machine Structural Limitation:** The machine locks arms at 90deg abduction - but per biomechanical analysis, the rear delt''s peak force production is in 45-60deg abduction; note this in programming as a limiter of peak contraction quality despite being S-tier for general hypertrophy and ease of use[^4][^13]

**The Key Insight for Shoulder LML Training:** Unlike most muscle groups, the lateral delt''s fully lengthened position (arm at side) is largely unavailable to dumbbell exercises due to zero gravity resistance at that position. This is why the cable lateral raise with a raised pulley - or side-lying dumbbell raise - are mechanically superior for lateral delt hypertrophy: they apply meaningful load precisely where the dumbbell cannot.[^1][^39][^6]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = '4fc0fb84-0582-45dc-9197-e44634eb1ea6'::uuid AND md5(chunk) = 'f9df2004f32351c6286f865020b60716';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: ROM Hierarchy for Shoulders - Top 5 Limiters',
      chunk = 'Ranked by how severely the limitation restricts **hypertrophic stimulus**:[^8][^5][^7]

| Rank | ROM Limiter | Joint / Movement | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------------|------------------------|
| **1** | **Shoulder Adduction (Arm-to-Side Range)** | Glenohumeral joint | **Critical** - the lateral delt reaches its fully lengthened position only when the arm is *below* the body in the adducted position; standard lateral raises do not reach this stretch unless using cables set at a raised height or side-lying variations[^1][^6][^9] | Lateral Raise (all), Cable Lateral Raise, Side-Lying Lateral Raise |
| **2** | **Shoulder External Rotation** | Glenohumeral joint | **High** - limits the overhead press bottom position depth and the arm path during Arnold press rotation; restricted ER stops the deltoid from being fully lengthened in the frontal/sagittal plane at the bottom of pressing exercises[^10][^11][^12] | Overhead Press, Arnold Press, Dumbbell Press |
| **3** | **Shoulder Horizontal Abduction** | Glenohumeral joint | **High** - restricts how far the arm can travel *behind* the body on rear delt flys and reverse crossovers; limits the loaded stretch on posterior deltoid isolation exercises[^13][^14][^15] | Rear Delt Fly, Reverse Cable Crossover, Reverse Pec Deck |
| **4** | **Shoulder Internal Rotation** | Glenohumeral joint | **Medium** - upright rows and behind-neck pressing require internal rotation at high abduction angles; less available rotation can shorten the ROM near the top of the lateral delt movement[^16][^17][^18] | Upright Row, Behind-Neck Press, Wide-Grip Cable Upright Row |
| **5** | **Thoracic Extension** | T-spine (T4-T8) | **Medium** - limits the ability to "chest up" and pack the scapulae at the start of pressing movements; a flat/rounded T-spine shortens the front delt''s effective pressing ROM and reduces overhead lockout depth[^19][^20] | Overhead Barbell Press, Seated Machine Press, Arnold Press |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = '75c85a51-dd0e-4e5c-b9eb-f41773579eeb'::uuid AND md5(chunk) = '68d57ff678fc06db55084af7d68e4602';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: SFR Quick Reference - Shoulders Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | Head | SFR | Key Strength |
|---|---|---|---|---|
| **S+ - Best Shoulder Exercise** | Single-Arm Cable Lateral Raise (Arm Behind Body) | Lateral | High | Loads lateral delt at fully lengthened arm-at-side stretch[^2][^4][^31] |
| **S** | Reverse Pec Deck | Posterior | High | Best rear delt machine; easy overload, deep stretch[^2][^4] |
| **S** | Reverse Cable Crossover | Posterior | High | Loaded stretch via crossed-arm starting position[^2][^30][^32] |
| **A - Excellent** | Machine Shoulder Press | Anterior/Lateral | High | Guided press; easy overload with deep stretch[^2][^4] |
| **A** | Seated Dumbbell Press | Anterior/Lateral | High | Free movement path + deeper eccentric than barbell[^2][^4][^11] |
| **A** | Arnold Press | Anterior/Lateral/Posterior | High | Full ROM rotation hits all three heads through unique arc[^26][^25][^12] |
| **A** | Side-Lying Lateral Raise | Lateral | High | Loaded stretch at arm-at-side using gravity[^4][^29] |
| **A** | Face Pull (Rope Cable) | Posterior | High | Rear delt + external rotator; adds horizontal abduction and external rotation work[^10][^34] |
| **A** | Cable Rear Delt Pull (Single, High Pulley) | Posterior | High | 45deg abduction = optimal rear delt moment arm[^13][^36] |
| **A** | Incline Dumbbell Rear Delt Fly | Posterior | High | Gravity stretch at bottom + chest support removes cheating[^14][^15] |
| **A** | Lean-Away Cable Lateral Raise | Lateral | High | Enhanced stretch vs. standard cable raise[^31][^33] |
| **A** | Lateral Raise Machine (Adjusted) | Lateral | High | Constant tension + loaded stretch with correct seat height[^27][^6] |
| **A** | Barbell Overhead Press (Standing) | Anterior/Lateral | High | Compound overload; foundational pressing[^19][^20] |
| **A** | Landmine Press | Anterior/Upper Pec | High | Unique diagonal vector; shoulder-friendly heavy overload[^38][^19] |
| **B - Good** | Seated Barbell Overhead Press | Anterior/Lateral | High | Full range with spotter; strict form[^7][^11] |
| **B** | Cable Lateral Raise (Bilateral Crossover) | Lateral | High | Loaded at bottom via crossed-arm start[^6][^9] |
| **B** | Dumbbell Bent-Over Rear Delt Fly | Posterior | High | Good isolation but technique-dependent[^14][^15] |
| **B** | Cable Upright Row (Rope) | Lateral/Upper Trap | Medium-High | Rope allows the hands to rotate during the pull[^17][^35] |
| **C - Moderate** | Standing Dumbbell Lateral Raise | Lateral | Medium | Zero tension at bottom - poor resistance curve[^1][^6] |
| **C** | Cable Front Raise | Anterior | Medium | Constant tension upgrade on dumbbell; still redundant[^30][^33] |
| **C** | Barbell Upright Row | Lateral/Upper Trap | Medium | shorter usable ROM reduces SFR[^16][^17] |
| **D - Lower Priority** | Dumbbell Front Raise | Anterior | Low | Redundant + zero bottom tension; F-tier per Nippard[^2][^30] |
| **D** | Behind-Neck Barbell Press | Lateral/Posterior | Medium (with mobility) | High shoulder mobility demand; use a front overhead press if the overhead position is hard to control[^21][^18] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = 'bce38663-5746-42a1-aa2a-22e2d12cce07'::uuid AND md5(chunk) = '1cdc4a182be29a7fdd007b92aaa06bed';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Shoulders

The deltoid has anterior, lateral, and posterior parts. Overhead presses emphasize the front of the shoulder, lateral raises emphasize the lateral deltoid, and reverse flys and rear delt pulls emphasize the back of the shoulder. Choose a comfortable arm path and control the weight through each rep.

Published studies (original reference numbers retained):

7. Coratella et al., 2022. Front vs Back and Barbell vs Machine Overhead Press: An Electromyographic Analysis and Implications For Resistance Training. Frontiers in Physiology. PMID 35936912.',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = 'ee3ca17f-5c60-4a47-aaf3-3aaf2fbae303'::uuid AND md5(chunk) = '91d2136224324acb72e733b8fdc7f9e1';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Barbell Overhead Press (Standing)** | Barbell | Anterior Deltoid, Lateral Deltoid | Triceps, Upper Trap, Serratus | High | Shoulder external rotation + thoracic extension at bottom[^19][^20] | Bar at upper chest, elbows slightly forward, ~90deg shoulder flexion/abduction | Arms fully locked overhead, elbows at ears | **High (A-Tier)** | ① Bar path: slight arc - over face at top, clavicle at bottom; ② Elbows slightly forward (not flared) at bottom; ③ Full lockout overhead[^19][^20] | Elbows flared excessively at bottom reduces anterior delt stretch and changes the pressing path; partial ROM overhead eliminates lockout ⚠️[^20] |
| **Seated Barbell Overhead Press** | Barbell | Anterior Deltoid, Lateral Deltoid | Triceps, Upper Trap | High | Shoulder external rotation; seated removes hip drive, increasing shoulder demand[^7][^11] | Bar lowered to upper chest, elbows at ~90deg shoulder abduction | Arms fully locked overhead | **High (A-Tier)** | ① Touch upper chest every rep; ② Slight arch in mid-back, glutes and upper back on pad; ③ Bring elbows slightly forward to line up with the bar at the bottom[^7][^11] | ⚠️ Bar not lowered to chest - partial press from forehead removes the lengthened position and reduces anterior delt stimulus by ~30-40%[^11] |
| **Behind-the-Neck Barbell Press** | Barbell | Lateral Deltoid, Posterior Deltoid, Anterior Deltoid | Triceps, Upper Trap | High | Shoulder external rotation + horizontal abduction (requires high shoulder mobility)[^21][^22] | Bar behind neck at ear level, elbows flared wide; shoulder in externally rotated, abducted position | Arms fully locked overhead | **High (shoulder mobile athletes only)** | ① Requires strong shoulder ER mobility pre-requisite; ② Wide grip (~1.5x shoulder width); ③ Control eccentric - don''t drop bar to neck[^21][^22] | ⚠️ Performing with insufficient shoulder ER mobility - combines internal rotation with high abduction (70-120deg) and truncates ROM[^18][^22] |
| **Barbell Upright Row (Wide Grip)** | Barbell | Lateral Deltoid, Upper Trap | Biceps, Anterior Delt, Supraspinatus | Medium | Shoulder internal rotation + abduction; elbows capped at shoulder height to keep the focus on the lateral delts[^16][^17] | Arms at sides, barbell at hip level | Elbows at shoulder height (~90deg abduction) - do NOT go higher | **Medium** | ① Wide grip (~1.5x shoulder width); ② Pull elbows *out and up* - not straight up; ③ Stop when elbows reach shoulder height[^17] | ⚠️ Pulling above 90deg shoulder abduction reduces productive ROM (above 90deg) - loads shift to trap not delt[^17] |
| **Barbell High Pull (Hang)** | Barbell | Posterior Deltoid, Upper Trap, Lateral Delt | Biceps, Erectors, Rhomboids | High | Hip hinge + shoulder horizontal abduction + elbow flexion - explosive multi-joint ROM[^23][^24] | Hip hinge, bar at hip level; full hip/shoulder flexion at stretch | Bar at chest height, elbows flared, full hip extension | **Medium** | ① Explosive hip drive initiates pull; ② Elbows travel wide and high; ③ Rear delt bias achieved by keeping elbows above bar[^23][^24] | Converting to a trap-dominant shrug vs. a shoulder-dominant high pull - elbows not leading the bar upward ⚠️[^23] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = 'f0d908eb-e328-4431-b0e3-6c86b7c52fa2'::uuid AND md5(chunk) = '4a6793a48f76886b9c97604746124dae';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: References',
      chunk = 'ROMRx +Bodybuilding educational notes: Triceps

The triceps straighten the elbow. The long head also crosses the shoulder, so overhead extensions place it in a longer position than pushdowns with the upper arm at the side. Keep the upper arm steady and control both the bending and straightening phases.

Published studies (original reference numbers retained):

1. PubMed PMID 35819335, 2023. Triceps brachii hypertrophy is substantially greater after elbow extension training performed in the overhead versus neutral arm position. European Journal of Sport Science.
4. Same study as reference 1: Triceps brachii hypertrophy is substantially greater after elbow extension training performed in the overhead versus neutral arm position. European Journal of Sport Science, 2023. DOI 10.1080/17461391.2022.2100279.
7. Kholinne et al., 2018. The different role of each head of the triceps brachii muscle in elbow extension. Acta Orthopaedica et Traumatologica Turcica. PMID 29503079.',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '037ebdfa-1efe-4c99-8c93-2750ce373508'::uuid AND md5(chunk) = '039c0cc1be4199402b3ca9318f3c283f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: ROM Hierarchy for Triceps - Top 5 Limiters',
      chunk = 'Ranked by severity of impact on **hypertrophic stimulus**:

| Rank | ROM Limiter | Joint / Movement | Muscle Affected | Impact on Hypertrophy | Most Affected Exercises |
|------|------------|-----------------|----------------|----------------------|------------------------|
| **1** | **Shoulder Flexion (Arm Overhead Position)** | Glenohumeral joint | Triceps Long Head (bi-articular) | **Critical** - the long head makes up ~55-60% of total triceps mass; placing the arm overhead stretches it at the shoulder, putting it in its fully lengthened position. The 40% greater hypertrophy of overhead vs. neutral-arm extensions is *purely* a function of this shoulder position[^1][^4][^6][^9]. Less available shoulder flexion stops the long head from reaching its fully stretched position | Overhead Cable Ext, DB Overhead Ext, EZ Bar Overhead, Skull Crusher (arm angle), Dumbbell Pullover Ext |
| **2** | **Elbow Flexion at Stretch Position (Depth of Eccentric)** | Humeroulnar joint | All 3 heads | **High** - regardless of shoulder position, the elbow must reach full flexion to place the triceps (especially the long head) in its maximally lengthened position; cutting the eccentric short (not allowing elbows to bend fully) directly reduces the loaded stretch amplitude; this is the most common error across ALL triceps exercises[^1][^5][^10] | All skull crushers, overhead extensions, dumbbell kickbacks, all pushdown variations |
| **3** | **Shoulder Mobility (Overhead Restriction)** | Glenohumeral joint + AC joint | Triceps Long Head | **High** - less available shoulder flexion stops the arms from reaching full overhead ROM, forcing accommodation (elbows flare out, torso compensates); any overhead position below true vertical significantly reduces long head lengthening[^1][^5][^9] | All overhead extension variations |
| **4** | **Elbow Full Extension at Peak Contraction** | Humeroulnar joint | Lateral Head, Medial Head, Long Head | **Medium-High** - all three heads of the triceps are maximally contracted at full elbow extension (0deg); intentionally stopping reps short of lockout (common with pushdowns and machine extensions) reduces peak contraction quality and stimulus for lateral and medial heads[^2][^11][^12] | Cable Pushdowns, Machine Tricep Extension, Dips, Close-Grip Bench Press |
| **5** | **Wrist Neutral / Elbow Valgus Position** | Radiocarpal joint + humeroulnar joint | All heads (load transfer issue) | **Medium** - excessive elbow flare (valgus) during pressing or skull crushers shifts load from triceps to pectorals and anterior deltoid; wrist extension under load can also shorten the ROM; an EZ bar allows a more angled wrist position but slightly reduces ROM vs. a straight bar[^13][^14][^15] | All pressing variations (CGBP, dips), all skull crusher variants, EZ bar curl |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '8d10be10-b4d3-476a-a5bd-6ea30d059bce'::uuid AND md5(chunk) = '24cc79129470ccb3ee029d7b40913e1e';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Parallel Bar Dips (Triceps Focus)** | Bodyweight | Triceps (all heads), Lateral Head | Pectorals, Anterior Deltoid | High | Elbow flexion depth + shoulder position; upright torso is the key variable for triceps vs. pec bias[^3][^20][^22] | Elbows at full flexion (~90deg-100deg), body at bottom - all three heads at stretch | Arms fully extended, elbows locked out at top | **High (A-Tier)** | ① Stay upright (no forward lean) for triceps bias; ② Full depth - elbows to 90deg+; ③ Full lockout at top[^3][^20][^22] | ⚠️ Leaning forward excessively (chest dip form) converts this to a pec-dominant movement; also: not achieving full depth removes triceps loaded stretch[^3][^22] |
| **Diamond Push-Up** | Bodyweight | Triceps (all heads), Medial Head | Pectorals, Anterior Deltoid | High | Elbow flexion at bottom - narrow hand position places greater elbow flexion demand[^20][^16][^22] | Chest near hands, elbows fully flexed - all triceps heads at stretch | Arms fully extended, elbows locked | **Medium (B-Tier)** | ① Hands form diamond under chest; ② Full depth - chest touches or near-touches hands; ③ Elbows track toward ribs (not flaring)[^20][^16] | Partial depth (not lowering chest to hands) removes triceps stretch ⚠️[^16] |
| **Pike Push-Up / Decline Push-Up** | Bodyweight | Triceps (overhead position), Long Head | Anterior Deltoid, Pectorals | High | Shoulder flexion - elevated feet increase shoulder flexion and long head lengthening vs. flat push-up[^5][^20] | Arms fully flexed, head near floor, hips elevated - overhead-like position for long head | Arms fully extended | **Medium (B-Tier)** | ① Feet elevated 12-18" for long head bias; ② Keep hips high throughout; ③ Full depth - head near floor[^5][^20] | Not elevating feet - removes the quasi-overhead shoulder position that biases the long head ⚠️[^5] |
| **Bench Dip** | Bodyweight | Triceps (all heads) | Anterior Deltoid, Pectorals | Medium-High | Elbow flexion + shoulder extension behind body[^3][^22] | Elbows fully flexed, body at lowest dip position | Arms fully extended, hands on bench, body elevated | **Low-Medium (C-Tier per Nippard)** | ① Keep back close to bench; ② Full depth (elbows 90deg+); ③ Add load on lap for progression - still less load than machine/cable alternatives[^3][^22] | ⚠️ Shoulders internally rotating and protacting at depth - the shoulder position at the bottom is harder to control; a parallel bar dip is another option[^3][^22] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = 'b6789bc6-0f54-4552-a418-aef1cccc3c0c'::uuid AND md5(chunk) = 'cb8f2990c69fe710437c33859abaa61b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Machine Tricep Extension (Overhead, Shoulder-Flexed)** | Machine | Triceps Long Head (primary), All Heads | None | High | Shoulder flexion - machine must be set to overhead/inclined arm position to lengthen long head; many machines allow this adjustment[^2][^5][^9] | Elbows fully flexed, arms overhead or inclined forward - long head loaded in stretch | Elbows fully extended | **High (A-Tier)** | ① Set machine to overhead/inclined arm position (not neutral-arm); ② Full elbow flexion at stretch; ③ Slow eccentric to stretch position[^2][^5] | ⚠️ Using neutral-arm machine position instead of overhead - eliminates the long head lengthening mechanism and converts to a glorified pushdown[^5] |
| **Machine Tricep Pushdown (Cam)** | Machine | Triceps Lateral Head, Medial Head | Long Head (minor) | High | Elbow extension; cam mechanism provides superior resistance profile vs. cable at end range[^2][^3] | Handles at chin/chest level, elbows at ~90deg | Full elbow extension, handles at sides | **High (A-Tier)** | ① Full lockout on every rep; ② Elbows fixed at sides; ③ Controlled eccentric[^2][^3] | Partial lockout - peak lateral/medial head contraction requires full elbow extension ⚠️[^2] |
| **Machine Dip (Assisted or Weighted)** | Machine | Triceps (all heads), Lateral Head (emphasis) | Pectorals, Anterior Deltoid | High | Elbow flexion depth + shoulder position; forward lean changes pec vs. tricep emphasis[^3][^22] | Elbows fully flexed, body at lowest position - triceps at maximum stretch | Arms fully extended, elbows locked | **High (A-Tier)** | ① Upright torso = tricep emphasis; forward lean = chest emphasis; ② Full depth - elbows to 90deg+; ③ Full lockout at top[^3][^22] | Not reaching full depth at bottom - removes triceps lengthened stretch; also: forward lean combined with full depth shifts more of the work toward the chest ⚠️[^22] |
| **Smith Machine Close-Grip Bench Press** | Machine | Triceps (all heads), Lateral Head | Pectorals | High | Elbow flexion + bar path; Smith fixes bar path - allows lifter to focus entirely on triceps ROM[^14][^15] | Bar at lower chest/sternum, elbows at ~45deg tuck | Full elbow extension, bar locked out | **Medium-High (A-Tier)** | ① Same grip and elbow position as barbell CGBP; ② Smith path removes balance demand - use for higher rep triceps focus; ③ Full ROM - bar to chest and full lockout[^14][^15] | Same as barbell CGBP: partial ROM at bottom and elbow flare ⚠️[^15] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = 'e186a7b9-3e55-4e0a-aeac-209ffc7e469c'::uuid AND md5(chunk) = '0bb8a5f8dd65c98fdf198c4c2b1930a2';
