-- Decision 5 Companion (Bonus wording/anatomical cleanup + Decision 6 canonical brand spelling)
-- 45 +Bodybuilding bonus chunks + 36 optional brand-only chunks = 81 rows.
-- Source: /workspace/research/decision5-injury-scrub-20261227/decision5-rombot-replacements-v1.json (sha256 5143bc83...)
-- Sets embedding = NULL on every updated row. Post-apply runbook MUST invoke embed-knowledge to regenerate embeddings.

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Back Exercise Library
### Stretch-Mediated Hypertrophy Edition | Latissimus Dorsi, Mid Traps, Rhomboids, Spinal Erectors, Teres Major

> **Science Basis:** This library applies long-muscle-length (LML) hypertrophy principles per Milo Wolf, Mike Israetel (RP Strength), and Jeff Nippard. Training the back at lengthened positions (full scapular protraction + shoulder overhead or in extension) drives superior or equivalent hypertrophy vs. contraction-focused training. For back training, this means **allowing full scapular protraction and shoulder elevation at the stretch position of every row and pulldown** - not just moving the arm, but letting the thoracic spine round into the stretch. SFR ratings are calibrated per Israetel''s Stimulus-to-Fatigue framework. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = '5aa0dd5f-2f89-4bea-8461-13a13f25d589'::uuid AND md5(chunk) = '571c1dfe7fd6db36d85a76f1ce5a0aec';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Exercise Library - Cable Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Seated Cable Row (Close Grip / V-Bar)** | Cable | Lat (lower fibers), Mid Trap, Rhomboid | Biceps, Rear Delt | High | Scapular protraction + thoracic flexion - Dr. Mike Israetel cues: "round your FULL back at the bottom"[^5][^12] | Torso forward, full spinal flexion, scapulae fully protracted, arms extended | Elbows pulled past torso, scapulae fully retracted, upright torso | **High (A-Tier)** | ① Full spinal + scapular protraction at bottom; ② Pull elbows down and in toward hips (lat bias); ③ Don''t lean back - upright torso at peak[^5][^12] | ⚠️ Refusing to let back round at bottom and locking scapulae early removes the loaded stretch - the key hypertrophy stimulus; pure arm pull becomes dominant[^5][^12] |
| **Seated Cable Row (Wide Grip)** | Cable | Mid Trap, Rhomboid, Rear Delt | Lat, Biceps | High | Scapular protraction + shoulder horizontal abduction range[^21][^16] | Arms wide, scapulae protracted, cables at shoulder height | Elbows pulled wide and back, scapulae fully retracted | **High (A-Tier)** | ① Wide bar/rope attachment; ② Pull elbows out and back - not down; ③ Think "touching shoulder blades together" as cue[^21][^16] | Pulling with narrow-elbow path on a wide-grip setup - negates trap/rhomboid bias; switches to lat row mechanics ⚠️[^21] |
| **Standing Cable Row / Low Cable Row** | Cable | Lat, Mid Trap, Rhomboid | Biceps, Rear Delt, Core | High | Scapular protraction + shoulder extension; stance limits how far arm can extend[^32][^33] | Arms fully extended forward, shoulder protracted, slight hip hinge | Elbows pulled past torso, scapulae retracted, hips stable | **High (A-Tier)** | ① Single-arm or dual; ② Full arm extension and scapular protraction at start; ③ Pull elbow to hip, not to shoulder[^32][^33] | Short ROM - arm only travels from 90deg to contracted; loses loaded stretch at full arm extension ⚠️[^32] |
| **Lat Pulldown (Wide Overhand, to Chest)** | Cable | Lat (thoracic + iliac fibers) | Teres Major, Biceps, Mid Trap | High | Shoulder flexion overhead - limits how far arms can rise in stretched position[^7][^34][^9] | Arms fully extended overhead (shoulder at ~150deg flexion), scapulae elevated | Bar touches upper chest, elbows pointing down, scapulae depressed | **High (S-Tier)** | ① Allow arms to fully extend overhead and FEEL lat stretch; ② Pull to upper chest - not chin; ③ Lead with elbows down, chest up[^9][^18] | ⚠️ Less shoulder flexion = arms cannot rise fully overhead; shrugging compensates; lat stretch is incomplete before rep begins - removes top-end ROM ⚠️[^7][^34] |
| **Lat Pulldown (Close Grip / Neutral)** | Cable | Lat (lower fibers), Teres Major | Biceps, Mid Trap | High | Shoulder flexion overhead + elbow flexion depth[^18][^35] | Arms fully extended overhead with neutral grip, scapulae elevated | Bar/handles pulled to upper chest, elbows tucked at sides | **High (A-Tier)** | ① Neutral V-bar or close grip; ② Pull bar to sternum - elbow tuck toward hips; ③ Full arm extension at top with scapular elevation[^18][^35] | Stopping arm extension early at top - only reaching 90deg instead of full overhead; cuts 30-40deg of lat stretch ⚠️[^36] |
| **Straight-Arm Cable Pulldown** | Cable | Lat (all fibers), Serratus, Teres Major | Triceps (long h...',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = '7fb1ddeb-520e-4012-aef4-b2085f854500'::uuid AND md5(chunk) = '35fd6077ddeb7474d5d9955b76af75ce';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Barbell Bent-Over Row (Overhand)** | Barbell | Lat, Mid Trap, Rhomboid | Biceps, Rear Delt, Erectors | Medium-High | Hip flexion (torso angle) + scapular protraction at stretch[^19][^14] | Arms fully extended, scapulae protracted, torso ~45deg; shoulder at ~90deg flexion/extension | Elbows pulled past torso, scapulae fully retracted | **High (A-Tier)** | ① Torso 45-70deg - not upright; ② Let scapulae protract fully at arm extension; ③ Elbows at 45deg for lat+trap blend[^20][^21] | ⚠️ Not allowing scapular protraction at bottom removes the loaded stretch - eliminates primary hypertrophy stimulus for lats and mid-traps[^4][^5] |
| **Barbell Bent-Over Row (Underhand / Supinated)** | Barbell | Lat (lower fibers), Biceps | Mid Trap, Rhomboid, Rear Delt | Medium-High | Hip flexion + less forearm supination range[^17][^21] | Arms extended, supinated grip, scapulae protracted at torso ~45deg | Elbows pulled to hips, scapulae retracted | **High (A-Tier)** | ① Supinated grip drives elbows down and in - biases lower lat; ② Full scapular protraction at stretch; ③ Control eccentric to full arm extension[^21] | Grip rotates to neutral under load - loses the supination advantage and shifts to overhand mechanics ⚠️[^17] |
| **Pendlay Row** | Barbell | Lat, Mid Trap, Rhomboid, Erectors | Biceps, Rear Delt | Medium-High | Hip flexion (torso ~parallel to floor) + scapular protraction[^14][^22] | Bar rests on floor with torso parallel; arms extended, full scapular protraction | Elbows pulled past torso at parallel - full scapular retraction | **Medium-High** | ① Torso parallel to floor each rep; ② Bar returns to floor with controlled eccentric; ③ Explosive concentric with intentional scap retraction at top[^14][^22] | Torso rising on each rep - gradually becomes an upright row, progressively reducing lat bias ⚠️[^19] |
| **T-Bar Row (Landmine)** | Barbell | Lat, Mid Trap, Rhomboid | Biceps, Rear Delt, Erectors | Medium-High | Hip flexion + scapular protraction; fixed angle limits eccentric depth[^20][^23] | Arms extended with chest near pad, scapulae protracted | Elbows behind torso at full retraction | **High (A-Tier)** | ① Use chest-supported variant if available for higher SFR; ② Allow full arm extension at bottom; ③ Dual grip positions - close for lat width, wider for mid-back thickness[^20][^24] | ⚠️ Half-rep rowing (elbows only pulled to torso level) removes peak contraction in rhomboids and mid-traps[^25] |
| **Rack Pull (Below Knee)** | Barbell | Spinal Erectors, Traps (Upper), Lats | Glutes, Hamstrings | Medium | Hip flexion + thoracic extension; partial ROM of deadlift[^14][^22] | Bar set 2-4" below kneecap; hip hinge, neutral spine | Standing lockout, full hip extension, scapulae depressed | **Medium** | ① Use as erector/trap overload tool; ② Full scapular depression at lockout - shrug up; ③ Brace before breaking bar off rack[^14][^22] | Lumbar rounding in starting position due to less hip hinge range - eliminates spinal erector pre-tension ⚠️[^13] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = 'a928ad32-491a-43a3-9881-4bdfe711a2b6'::uuid AND md5(chunk) = 'c730bb776284067262b71c0eaed1fc39';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Machine Chest-Supported Row** | Machine | Mid Trap, Rhomboid, Lat | Rear Delt, Biceps | High | Scapular protraction - machine limits how far forward arms travel at stretch[^28][^25][^24] | Arms fully extended, chest against pad, scapulae fully protracted and "spread apart" | Elbows pulled past torso level, scapulae fully retracted and squeezed | **High (S-Tier)** | ① Full arm extension at stretch - don''t choke up on handles; ② Allow scapulae to fully spread/protract; ③ 3 grip positions - alternate for width vs. thickness bias[^20][^38][^24] | ⚠️ Locking scapulae in retraction throughout = eliminates the loaded stretch - the primary hypertrophy advantage of this exercise vs. barbell rows[^4][^25] |
| **Machine Lat Pulldown (Plate-Loaded or Selectorized)** | Machine | Lat, Teres Major | Biceps, Mid Trap, Rear Delt | High | Shoulder flexion overhead - same fundamental limitation as cable pulldown[^34][^9] | Arms overhead at full extension (150-180deg shoulder flexion), scapulae elevated | Handles pulled to upper chest, scapulae depressed and retracted | **High (S-Tier)** | ① Seat height: thighs secured, chest tall; ② Full arm extension overhead with lat stretch before each rep; ③ Pull to upper chest - lead with elbows[^20][^9] | ⚠️ Not completing the top-end stretch (less shoulder flexion) removes the lengthened position entirely - only the contracted portion of the lat is trained[^7][^34] |
| **Machine Row (Hammer Strength / Plate-Loaded)** | Machine | Lat, Mid Trap, Rhomboid | Biceps, Rear Delt | High | Scapular protraction + shoulder extension; machine cam limits stretch depth[^20][^28] | Chest on pad, arms extended forward, scapulae protracted | Handles pulled to sides with elbows past torso, scapulae fully retracted | **High (A-Tier)** | ① Full arm extension with chest firm against pad; ② Unilateral mode: greater ROM per arm than bilateral; ③ Omni-grip approach - try different handle angles per set[^20][^38] | Partial range - arms pulled back only to 90deg elbow bend; misses 30-40deg of peak contraction ROM in rhomboids and mid-trap ⚠️[^20] |
| **Seated Row Machine (Cable or Cam)** | Machine | Mid Trap, Lat, Rhomboid | Biceps, Rear Delt | High | Scapular protraction; machine typically enforces upright torso, limiting forward lean[^17][^31] | Arms fully extended, scapulae protracted, upright torso | Elbows pulled past torso at scapular full retraction | **High (A-Tier)** | ① Don''t cheat with torso lean - machine seat should fix position; ② Full arm extension at stretch; ③ Close grip = lat emphasis; wide grip = mid-back emphasis[^17][^31][^21] | ⚠️ Torso rocking backward generates momentum - shortens effective ROM and shifts load off back onto erectors and hips[^32] |
| **Machine Shrug (Plate-Loaded or Smith)** | Machine | Upper Trap | Levator Scapulae, Mid Trap | Low | Head and neck position affects how the neck feels as the shoulders elevate[^31][^16] | Arms fully extended, scapulae fully depressed (trap at full length) | Full upward scapular elevation - trap fully contracted | **Medium** | ① Full depression pause at bottom; ② Straight vertical path only; ③ 1-2 sec hold at top for peak trap contraction[^31][^16] | Not achieving full scapular depression at start - trap never reache...',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = 'd242900b-1ef3-47bc-8182-c02a924d8b62'::uuid AND md5(chunk) = '46fcc725cf05d2b3800258ff0b804c4b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Single-Arm Dumbbell Row (Bench-Supported)** | Dumbbell | Lat, Mid Trap | Biceps, Rear Delt | High | Shoulder extension + scapular protraction; bench height limits how far arm can drop[^26][^27] | Arm fully extended toward floor, shoulder protracted forward and "dropped" into stretch | DB pulled to hip, elbow behind torso, scapulae retracted | **High (A-Tier)** | ① Allow shoulder to drop/protract fully at bottom; ② Pull elbow toward hip - not shoulder; ③ No torso rotation[^26][^27] | ⚠️ Shoulder NOT allowed to protract at stretch position - removes 30-40deg of lat ROM and eliminates the loaded stretch advantage[^26][^27] |
| **Dumbbell Chest-Supported Row** | Dumbbell | Mid Trap, Rhomboid, Lat | Rear Delt, Biceps | High | Scapular protraction + thoracic extension; bench angle limits stretch depth[^28][^29] | Arms hanging fully, shoulders protracted and elevated off bench | Elbows pulled past torso level, scapulae fully retracted | **High (S-Tier)** | ① Full arm hang at bottom - don''t grip the bench; ② Allow shoulder blades to spread apart (protract) fully; ③ Lead with elbows back and up[^20][^28][^29] | Not allowing full arm extension at bottom - shortens ROM by 30-40% and removes loaded mid-back stretch ⚠️[^4][^28] |
| **Incline Dumbbell Row (Prone)** | Dumbbell | Lat, Mid Trap | Rhomboid, Rear Delt, Biceps | High | Scapular protraction + glenohumeral extension at ~45deg bench[^29][^23] | Arms hanging toward floor, full scapular protraction with incline ~45deg | DB pulled to hips, elbows past torso, scapulae retracted | **High (A-Tier)** | ① Set bench to 30-45deg; ② Full arm hang with shoulder forward-drop at start; ③ Drive elbows toward hips, not shoulders[^29][^23] | Partial eccentric - not letting arms drop to full extension due to fatigue; eliminates lat stretch position ⚠️[^26] |
| **Dumbbell Pullover (Back-Focus)** | Dumbbell | Lat, Serratus, Long Head Triceps | Teres Major, Pec (costal) | High | Shoulder flexion overhead - primary ROM limiter for full lat stretch[^30][^10] | DB overhead at ~160-180deg shoulder flexion (arm behind head) | DB over chest, shoulder in ~90deg of extension | **Medium-High** | ① Straight arm (slight bend); ② Reach as far overhead as shoulder flexion allows; ③ Keep ribcage down - no lumbar hyperextension[^30][^10] | ⚠️ Less overhead shoulder flexion stops DB reaching behind head - removes 50%+ of lat stretch ROM; lumbar extension compensates, reducing lat load[^10] |
| **Dumbbell Shrug** | Dumbbell | Upper Trap | Levator Scapulae, Mid Trap | Low | Cervical/thoracic lateral flexion; neck position limits clean trap isolation[^31][^16] | Arms fully extended, scapulae depressed (trap fully stretched) | Scapulae fully elevated - full upward trap shrug | **Medium** | ① Full depression hold at bottom for max stretch; ② Straight vertical elevation - no elbow bend; ③ Pause 1-2 sec at top[^31][^16] | Partial shrug - elbows bent or torso heaving, removing load from trap and converting to an upright row ⚠️ |
| **Dumbbell Romanian Deadlift** | Dumbbell | Spinal Erectors, Hamstrings, Glutes | Lat (stabilizer), Mid Trap | High | Hamstring flexibility + hip hinge depth; limits how far hips can hinge without spinal rounding[^13][^14] | DBs at mid-shin level, hi...',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = 'ebd565f0-8305-4e1f-8160-e51b241665e7'::uuid AND md5(chunk) = '082901ecc5f27c4bdf1cb214cbdaaf1b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Back Exercise Library: SFR Quick Reference - Back Exercises Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Bang for Buck** | Machine Chest-Supported Row | High | Full ROM mid-back, eliminates lower back fatigue, easy to overload[^20][^28] |
| **S** | Machine Lat Pulldown (Plate-Loaded) | High | Deep lat stretch + easy overload, tracks progress clearly[^20][^9] |
| **S** | Seated Cable Row (Close Grip) | High | Full-spine protraction stretch + constant tension throughout ROM[^5][^12] |
| **A - Excellent** | Dumbbell Chest-Supported Row | High | Maximum mid-back stretch + arm hang freedom[^20][^29] |
| **A** | Lat Pulldown (Wide/Medium, to Chest) | High | Best lat width exercise; full overhead stretch when mobility allows[^18][^9] |
| **A** | Barbell Bent-Over Row (Overhand) | High | Heavy load + full stretch; foundational compound[^20][^21] |
| **A** | Barbell Bent-Over Row (Underhand) | High | Lower lat bias + strong biceps integration[^17][^21] |
| **A** | Single-Arm DB Row | High | Full stretch with shoulder protraction, unilateral ROM freedom[^26][^27] |
| **A** | Straight-Arm Cable Pulldown | High | Isolates lat through full shoulder flexion arc[^7][^9] |
| **A** | Cable Pullover (Kneeling) | High | Constant tension lat stretch + no lower back demand[^38][^9] |
| **A** | Cable Single-Arm Row | High | Full ROM row without torso compensation[^32][^37] |
| **A** | Hammer Strength Row (Unilateral) | High | Machine stability + full arm extension ROM[^20][^38] |
| **A** | T-Bar Row (Chest-Supported) | High | Heavy load + controlled mid-back stretch[^20][^24] |
| **B - Good** | Seated Cable Row (Wide Grip) | High | Mid-trap and rhomboid thickness focus[^21][^16] |
| **B** | Face Pull (Rope Cable) | Medium-High | Rear delt + trap + external rotator blend[^15][^31] |
| **B** | Incline Dumbbell Row (Prone) | High | Chest-supported alternative with DB freedom[^29][^23] |
| **B** | Lat Pulldown (Close Grip / Neutral) | High | Lower lat emphasis + elbow tuck ROM[^18][^35] |
| **B** | Dumbbell Pullover | Medium-High | Overhead lat stretch, but pec co-activation reduces isolation[^30][^10] |
| **B** | Low Row Machine | High | Lower lat focus with stable platform[^8][^9] |
| **C - Moderate** | Pendlay Row | Medium-High | Full reset = full protraction stretch, but high erector demand[^14][^22] |
| **C** | Dumbbell RDL | Medium-High | Erector + posterior chain; not a pure back exercise[^13][^14] |
| **C** | Machine Shrug | Medium | Short ROM; upper trap only[^31][^16] |
| **C** | Dumbbell Shrug | Medium | Moderate trap isolation; lower SFR than rows[^31][^16] |
| **D - Lower Priority** | Rack Pull | Medium | Partial ROM; mostly erector/trap overload tool[^14][^22] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Back.md',
      embedding = NULL
  WHERE id = 'f20d2eed-f013-4d23-acdd-4a59d1091ee4'::uuid AND md5(chunk) = '132648c0cd91fc16ae7b5d81da3955d3';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: SFR Quick Reference - Biceps Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Overall** | Bayesian Cable Curl (Face-Away) | High | Only exercise loading biceps at full shoulder-extension + elbow-extension lengthened position simultaneously[^3][^5][^8][^7] |
| **S** | Machine Preacher Curl | High | Locked position + machine cam resistance curve + distal biceps loading[^3][^5] |
| **S** | Dumbbell Preacher Curl (45deg) | High | Distal biceps loaded stretch: 10.3% growth at distal site[^2][^6] |
| **S** | Preacher Hammer Curl | High | Best brachialis exercise with preacher-pad stretch loading[^3][^5] |
| **A - Excellent** | EZ Bar Curl | High | Best barbell-based wrist-friendly biceps compound[^3][^5] |
| **A** | Incline Dumbbell Curl | High | Proximal biceps: 11.2% growth; long-head shoulder-extension bias[^2][^6] |
| **A** | Lying Flat Bench DB Curl | High | Extreme long-head shoulder extension - most stretch of any DB variation[^5] |
| **A** | Hammer Curl (Dumbbell) | High | Best standalone brachialis builder[^5][^10] |
| **A** | Inverse Zottman Curl | High | Combines brachialis concentric + lengthened biceps eccentric[^3][^5] |
| **A** | Cheat Curl (EZ or Barbell) | High | Heavier eccentric overload in lengthened position - requires strict eccentric[^5] |
| **A** | Cable Preacher Curl | High | Constant tension upgrade vs. free-weight preacher[^3][^5] |
| **A** | Single-Arm Cable Curl | High | Constant tension at lengthened position vs. DB curl[^5][^7] |
| **A** | Rope Hammer Curl (Cable) | High | Best brachialis/brachioradialis cable option[^5][^13] |
| **A** | Dumbbell Zottman Curl | Medium-High | Full elbow flexor development in one movement[^5][^13] |
| **B - Good** | Standing Dumbbell Curl | High | Reliable; versatile; no strict eccentric limitation[^5][^9] |
| **B** | Standard Barbell Curl | Medium-High | High overload potential; suboptimal resistance profile[^3][^5] |
| **B** | High Cable Curl | Medium | Short-head finisher; shoulder-flexed position[^5] |
| **B** | Chin-Up | Medium-High | Lats usually limiting factor before biceps[^5] |
| **B** | Concentration Curl | Medium-High | Good peak contraction; short-head bias[^5][^12] |
| **B** | Cross-Body Cable Curl | Medium-High | Long-head bias variation[^5][^9] |
| **C - Moderate** | Close-Grip Barbell Curl | Medium-High | Long-head bias; basic variation[^9][^12] |
| **C** | Scott Curl | Medium | Tension drops at full extension - inferior to 45deg preacher[^5] |
| **C** | Drag Curl | Medium-High | Elbow-behind-body cue; small muscle-length change[^5][^9] |
| **C** | TRX / Ring Curl | Medium | Good bodyweight option; less room for load progression[^5] |
| **D - Lower Priority** | Resistance Band Curl | Low-Medium | Inverse resistance profile - highest tension where biceps is shortest[^5][^7] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = '243a855e-98d8-40b4-b039-e0ab6c3afcb6'::uuid AND md5(chunk) = '05d131e34e213fa2ce0e498d23b474d5';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Standing Dumbbell Curl** | Dumbbell | Biceps Brachii (both heads) | Brachialis, Brachioradialis | High | Elbow flexion + wrist supination; same shoulder position cues as barbell curl[^5][^9] | Elbow at full extension, arm at side | Elbow at full flexion (~145deg), wrist supinated | **High (A-Tier)** | ① Full elbow extension at start; ② Supinate wrist as you curl (neutral at bottom, fully supinated at top); ③ Alternate or bilateral - both equally effective[^5][^9] | Partial ROM at bottom (not fully extending elbow) ⚠️; also: elbow drift forward removes long-head shoulder-extension component[^9] |
| **Incline Dumbbell Curl (45deg-60deg)** | Dumbbell | Biceps Long Head (proximal bias), Biceps Brachii | Brachialis | High | Shoulder extension position - bench angle determines stretch depth; arm hangs behind body[^2][^5][^6][^9] | Arm hanging straight behind body at incline - long head stretched at shoulder joint in extension (~-20 to -30deg shoulder) | Elbow at full flexion, wrist supinated | **High (A-Tier)** | ① Bench at 45-60deg (not 90deg - 90deg = standard curl); ② Let arm hang *fully* behind body - don''t hold the arm forward; ③ Full supination at top[^2][^6][^9] | ⚠️ Bringing elbow forward at the start - removes the shoulder-extension long-head stretch that is the entire purpose; 11.2% proximal biceps growth vs. 8.3% for preacher curl depends on this full shoulder-extended start position[^2][^6] |
| **Lying Flat Bench DB Curl** | Dumbbell | Biceps Brachii (long head extreme stretch) | Brachialis | High | Shoulder extension - flat bench forces maximum shoulder extension stretch; most extreme long-head lengthened position available with DBs[^5][^9] | Arm fully hanging below bench level - maximum long head shoulder extension | Elbow at full flexion above chest | **High (A-Tier)** | ① Lie face-up, arms off bench sides hanging down; ② Full hang at bottom for extreme stretch; ③ Use a light load - stretch position is maximally demanding[^5][^9] | Not letting arm fully hang below bench level - defeats the entire purpose of the flat bench variation vs. standard curl ⚠️[^5] |
| **Hammer Curl (Dumbbell)** | Dumbbell | Brachialis, Brachioradialis, Biceps Brachii (reduced) | Forearm Flexors | High | Elbow flexion ROM; neutral grip keeps the forearm from turning palm-up - brachialis dominant[^3][^5][^10][^12] | Elbow at full extension, neutral grip (thumb up) | Elbow at full flexion (~145deg), neutral grip maintained | **High (A-Tier)** | ① Neutral grip throughout - no rotation; ② Full extension at start; ③ "Thumb faces ceiling at top" to ensure neutral grip maintained at peak[^5][^10][^12] | ⚠️ Supinating at top - converts to a standard curl; also: elbow drift forward reduces brachialis loading in lengthened position[^10] |
| **Preacher Curl (Dumbbell)** | Dumbbell | Biceps Brachii (distal bias / short head) | Brachialis | High | Elbow extension at bottom - preacher locks shoulder in flexed position, shortening long head at hip; tension is highest at bottom stretch (distal region)[^2][^3][^5][^6] | Elbow at near-full extension on pad - preacher bench locks shoulder into ~40-60deg flexion; long head shortened at shoulder but distal region maximally loaded | Elbow at full flexion (~145deg) | **High (S-Tier per N...',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = '2f3aba61-f293-482a-bd8e-d23ceb52c791'::uuid AND md5(chunk) = 'ea70e0821f4c92941c4b1de6ed16c9db';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Exercise Library - Cable Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Bayesian Cable Curl (Face-Away, Low Pulley)** | Cable | Biceps Long Head (primary), Biceps Brachii | Brachialis | High | Shoulder extension - arm behind body is the key ROM variable; elbow must NOT drift forward[^3][^5][^8][^15][^7] | Arm extended behind body (~-20 to -30deg shoulder extension), cable pulling from low pulley - long head fully stretched at shoulder AND elbow | Elbow at full flexion, lean slightly forward to maintain cable tension at top | **High (S-Tier - Best Biceps Exercise per Nippard and Henselmans)** | ① Facing away from cable, 1-2 steps forward for shoulder-extension stretch; ② Elbow stays behind body throughout (never drifts forward); ③ Lean torso slightly forward at top to keep tension on the cable - gives peak contraction[^3][^5][^8][^15][^7] | ⚠️ Elbow drifting forward as the curl reaches mid-range - immediately shortens the long head at the shoulder and removes the defining benefit of this exercise; also: standing too close to the stack (no stretch at start)[^8][^15][^7] |
| **Standard Cable Curl (Low Pulley, Facing)** | Cable | Biceps Brachii (both heads) | Brachialis | High | Elbow flexion ROM; facing cable means least tension at bottom (full extension) where tension cable is most slack[^5][^7] | Elbow at full extension, facing pulley - cable nearly slack at lengthened position | Elbow at full flexion - peak tension here | **High (A-Tier)** | ① Use low pulley; ② Full elbow extension at bottom - even if tension is minimal; ③ Elbows at sides, no forward drift[^5][^7] | ⚠️ Only training mid-range (elbow 45-90deg) because tension is highest there - misses the full ROM and reduces distal hypertrophic stimulus[^7] |
| **High Cable Curl (Overhead Cable Curl)** | Cable | Biceps Short Head (bias), Biceps Brachii | Brachialis | Medium-High | Shoulder flexion position; elbow elevated - long head shortened at shoulder; emphasizes short head and distal region[^5][^7][^9] | Arm at full extension overhead - elbow at full extension, shoulder at ~90deg flexion | Elbow at full flexion, hand approaching head | **Medium (B-Tier)** | ① Cable set at ~head height or above; ② Full elbow extension at start; ③ Good short-head finisher - not a primary builder[^5][^7] | Elbow not fully extending at start - misses the short-head stretched position that is the purpose of this variation ⚠️[^5] |
| **Single-Arm Cable Curl (Low Pulley, Supinated)** | Cable | Biceps Brachii (both heads) | Brachialis | High | Elbow flexion ROM; constant tension throughout provides advantage over DB at bottom[^5][^7] | Elbow at full extension, arm at side, cable at low pulley | Elbow at full flexion, wrist supinated | **High (A-Tier)** | ① Low pulley; ② Full extension at start; ③ Supinate wrist as elbow flexes - maximize biceps peak contraction[^5][^7] | Partial ROM at bottom (arm not fully extending) - misses constant-tension advantage at the stretched position vs. dumbbell ⚠️[^7] |
| **Cable Preacher Curl (Low Pulley, Pad)** | Cable | Biceps Brachii (distal bias) | Brachialis | High | Elbow extension at bottom - same shoulder-flexion locked position as DB preacher curl; cable adds constant tension[^3][^5] | Elbow at near-full extension on preacher pad - consistent tension vs. DB preacher | Elbow at full flexio...',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = '682d74de-44f9-444b-bfa8-5526a9249b1b'::uuid AND md5(chunk) = '186816d39f529291d78f2abaade0a4ba';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Key Science Notes - What the Research Actually Says',
      chunk = '**The Biceps Stretch-Mediated Debate: Resolved:**

- The biceps MAY lack the titin-based passive tension mechanism that drives stretch-mediated hypertrophy in larger muscles; its sarcomeres may not sufficiently extend onto the descending limb of the length-tension curve[^1]
- **However:** All 3 direct studies comparing longer vs. shorter elbow flexor training show favorable results for *longer* muscle length training[^4]
- Training the bottom 0-50deg of elbow flexion produces **triple the distal hypertrophic growth** vs. top 80-130deg[^7]
- **Practical resolution:** Both positions produce distinct regional growth. The lengthened position (Bayesian, incline curl) builds the proximal/mid biceps and long head; the preacher position builds the distal biceps and short head. Together they build the complete biceps[^2][^6]

**⚠️ Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**

- ⚠️ **Bayesian Cable Curl with Elbow Drift:** Any forward drift of the elbow converts this from a lengthened-position exercise to a standard cable curl - entirely removing the shoulder-extension mechanism responsible for its S-tier status[^8][^15][^7]
- ⚠️ **Preacher Curl (Any Variant) with Partial Bottom Extension:** Research shows the most growth-stimulating load is at the bottom of the ROM (distal hypertrophy, 10.3% growth); stopping short of full extension removes this stimulus entirely[^6][^2]
- ⚠️ **Resistance Band Curl:** The band''s resistance profile is the *inverse* of LML hypertrophy science - maximum resistance is in the contracted (shortened) position, minimum resistance in the stretched (lengthened) position; this directly reduces stimulus where the science says it should be highest[^5][^7]
- ⚠️ **Scott Curl vs. 45deg Preacher Curl:** Vertical pad removes ALL tension at full extension (gravity acts along the arm, not against it); the 45deg preacher pad maintains meaningful tension at the bottom; this is a direct ROM-based hypertrophy difference between near-identical exercises[^5]
- ⚠️ **Any Curl Stopping Short of Full Elbow Extension:** Evidence consistently shows the 0-50deg range (nearly fully extended elbow) is the highest-stimulus zone; partial reps skipping full extension leave the most hypertrophy-productive range of the curl completely untrained[^4][^7]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = '7b5509eb-f919-40c3-a10b-a49be02fe8b4'::uuid AND md5(chunk) = 'fa8d71328253dd4489c475bbf168fc65';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Biceps Exercise Library
### Stretch-Mediated Hypertrophy Edition | Biceps Brachii (Long Head / Short Head), Brachialis, Brachioradialis

> **Critical Science Context - The Biceps Controversy:** The biceps are one of the most debated muscles in LML (long-muscle-length) hypertrophy research. Unlike quads and hamstrings, the biceps may not respond to the same *titin-based passive tension* mechanism at long muscle lengths because their sarcomeres may not extend far onto the descending limb of the length-tension curve. **However**, 3 of 3 direct studies comparing shorter vs. longer muscle length training in the elbow flexors *all* showed favorable results for longer-length training. A 2025 RCT found the incline curl produced greater *proximal* (upper) biceps growth (11.2% vs. 8.3%) while the preacher curl produced greater *distal* (lower) growth (10.3% vs. 6.4%). Training the bottom 0-50deg of elbow flexion (lengthened) produces *triple* the distal growth vs. the top 80-130deg (shortened). **Practical conclusion:** Both the lengthened position (Bayesian cable curl, incline curl) and the mid-range contracted position (preacher curl, machine curl) are valuable - and they train different regions of the same muscle. Neither replaces the other. SFR ratings per Nippard''s 2024 biceps tier list and Henselmans'' framework. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = 'adee06f9-d92b-4595-8e05-e91dffea9435'::uuid AND md5(chunk) = '60531d684a7ea78ad9547948daa5b47b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Calves Exercise Library
### Stretch-Mediated Hypertrophy Edition | Gastrocnemius (Medial / Lateral Head), Soleus

> **The Most Unique ROM Science in the Entire ROMRx +Bodybuilding Series:** Calves are the only major muscle group where **lengthened partial ROM has been shown to produce MORE hypertrophy than full ROM** in a direct comparison. A 2023 study (42 women, 8 weeks) split calf training into three groups: (1) lengthened partials only (bottom stretch pocket), (2) full ROM, (3) shortened partials (top/contracted pocket). Results: **Lengthened partials = +15.2% medial gastrocnemius growth vs. +6.7% for full ROM vs. +3.4% for shortened partials**. This makes the *stretch position* - and spending maximal time there - the most critical ROM variable for calf hypertrophy, not total ROM coverage. Additionally: a landmark 2023 study confirms that **standing (knee-straight) calf raises produce 12.4% lateral gastrocnemius and 9.2% medial gastrocnemius growth vs. 1.7% and 0.6% for seated (knee-bent)**. The seated calf raise trains the soleus equally to standing - but produces essentially *zero* gastrocnemius growth. The programming conclusion: standing calf raises are the higher-priority exercise for most lifters; seated raises add soleus volume with no gastrocnemius cost. SFR ratings calibrated per current evidence and Nippard''s framework. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7][^8]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '6b1aba83-1db4-4686-a022-1843275c86cb'::uuid AND md5(chunk) = '7d4695da01a38955c2ec8e06d604cc1f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: SFR Quick Reference - Calves Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Exercise** | Standing Calf Raise Machine (Full Stretch Pause) | High | 12.4% lateral + 9.2% medial gastroc growth; highest gastrocnemius + soleus stimulus simultaneously[^2][^5] |
| **S** | Donkey Calf Raise Machine | High | Additional hip-hinge gastrocnemius-origin stretch beyond standing variant[^11][^12] |
| **A - Excellent** | Leg Press Toe Press (Knee Straight) | High | Nippard S-Tier; gravity + machine allows very heavy gastrocnemius overload[^3][^4] |
| **A** | Seated Calf Raise Machine | High | Best soleus isolation; equal soleus growth to standing with zero gastrocnemius dilution[^2][^4][^5] |
| **A** | Single-Leg DB Calf Raise (On Step) | High | Unilateral load enables heavier stimulus per leg than bilateral[^10] |
| **A** | Dumbbell Donkey Calf Raise | High | Bodyweight-accessible donkey position with unilateral load option[^11][^12] |
| **A** | Smith Machine Calf Raise (On Step) | High | Stable heavy overload with full ROM; excellent for high-rep sets to failure[^10] |
| **A** | Barbell Donkey Calf Raise | High | Loaded donkey position with barbell at hip for heavy overload[^11][^12] |
| **A** | Single-Leg Bodyweight Calf Raise (On Step) | High | Best home/travel option; full ROM on step is the key variable[^10] |
| **A** | Cable Standing Calf Raise (On Step) | High | Constant tension at stretch position - advantage over free weight[^10] |
| **B - Good** | Barbell Standing Calf Raise (On Step) | Medium-High | High load potential; balance limits ROM focus[^10] |
| **B** | Bilateral DB Standing Calf Raise (On Step) | High | Reliable; uses a step[^10] |
| **B** | Seated DB Calf Raise | Medium-High | Soleus substitute when machine unavailable[^2][^4] |
| **B** | Bodyweight Donkey Calf Raise | High | Good gastrocnemius ROM; less load available[^11][^12] |
| **B** | Resistance Band Calf Raise (On Step) | Medium | Functional substitute; less consistent tension[^10] |
| **C - Moderate** | Bilateral BW Calf Raise (On Step) | Medium | Good ROM; load too low for intermediate+[^10] |
| **C** | Seated Barbell Calf Raise | Medium | Adequate soleus tool; requires padding setup[^2][^4] |
| **C** | Cable Seated Calf Raise | Medium-High | Soleus option with constant tension[^2][^4] |
| **C** | Wall Calf Stretch | Low | ROM tool, not hypertrophy driver[^14][^15] |
| **D - Lower Priority** | Flat Floor Any Calf Raise | Low | Zero dorsiflexion = zero loaded stretch = no stretch-mediated hypertrophy[^1][^10] |
| **D** | Jump Rope | Low | No loaded stretch position; conditioning only[^10] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '6e608105-027e-4405-ade3-30c0735540f6'::uuid AND md5(chunk) = '7c30955498491325371b7787f8ff69f8';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Single-Leg Dumbbell Calf Raise (On Step)** | Dumbbell | Gastrocnemius (Medial + Lateral), Soleus | Balance/stabilizer complex | High | Ankle dorsiflexion - single leg demands greater stability; contralateral DB is preferred[^10] | Heel dropped below step level at full dorsiflexion | Heel at maximum single-leg plantarflexion | **High (A-Tier)** | ① DB in same hand as working leg (ipsilateral) OR use free hand on rack for balance and DB in working-leg-side hand; ② Full heel drop; ③ 2-sec pause at stretch[^10] | Not dropping heel below step - same stretched-position error as bilateral standing; especially acute single-leg due to balance distraction ⚠️[^10] |
| **Bilateral Dumbbell Standing Calf Raise (On Step)** | Dumbbell | Gastrocnemius, Soleus | None | High | Ankle dorsiflexion - same as all standing calf raises; DBs add load without a machine[^10] | Heels dropped below step | Heels at full plantarflexion | **High (A-Tier)** | ① Both heels drop simultaneously; ② DBs at sides; ③ Full stretch pause[^10] | Not using a step - flat-floor dumbbell calf raises have zero dorsiflexion range and zero hypertrophic stretch stimulus ⚠️[^10] |
| **Seated Dumbbell Calf Raise (Knee-Bent)** | Dumbbell | Soleus | Gastrocnemius (minimal) | Medium-High | Ankle dorsiflexion + balance on stool or bench; DBs on knees[^2][^4] | Heel dropped below floor or step, knee at ~90deg | Heel at full plantarflexion | **Medium-High (A-Tier for Soleus)** | ① Feet on plates or steps; ② DB on quad; ③ Knee stays at 90deg[^2][^4] | Knee extending under load - gastrocnemius takes over, reducing soleus isolation ⚠️[^4] |
| **Dumbbell Donkey Calf Raise (Single-Leg Bent Over)** | Dumbbell | Gastrocnemius | Soleus | High | Ankle dorsiflexion + hip flexion; single-leg increases gastrocnemius demand per rep[^11][^12] | Heel dropped, torso hinged, single-leg - maximum gastrocnemius stretch | Single-leg heel fully raised | **High (A-Tier)** | ① Lean torso forward ~90deg onto support (rack or bench); ② Full single-leg heel drop; ③ DB for ipsilateral load if needed[^11][^12] | Same hip-hinge abandonment error as machine donkey version ⚠️[^12] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = 'aab05d2f-c07e-4186-a656-a02456274cfe'::uuid AND md5(chunk) = 'dbf83f25d6ca5c160d2a8025cd8d060f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Bodyweight Donkey Calf Raise (Bent Over, Two-Leg)** | Bodyweight | Gastrocnemius | Soleus | High | Ankle dorsiflexion + hip flexion - bodyweight version of the gold standard[^11][^12][^13] | Heel dropped below step, torso hinged ~90deg | Heels fully raised, hip hinge maintained | **High (A-Tier - for bodyweight options)** | ① Lean torso onto bench/rack; ② Full heel drop below step/platform; ③ Hip hinge must be maintained throughout[^11][^12][^13] | Not hinging at hip (torso upright) or not using a step - eliminates both gastrocnemius-specific advantages of this variation ⚠️[^12] |
| **Single-Leg Bodyweight Calf Raise (On Step)** | Bodyweight | Gastrocnemius, Soleus | Balance complex | High | Ankle dorsiflexion - uses a step; single-leg makes bodyweight more challenging[^10] | Heel dropped below step | Heel at full single-leg plantarflexion | **High (A-Tier - best home/bodyweight calf option)** | ① Use stair edge or weight plates; ② Full heel drop - pause at bottom; ③ Free hand lightly touches wall (balance only, not for unloading)[^10] | Not using a step - flat floor bodyweight calf raises produce essentially no loaded stretch stimulus ⚠️[^10] |
| **Bilateral Bodyweight Calf Raise (On Step)** | Bodyweight | Gastrocnemius, Soleus | None | High | Ankle dorsiflexion - uses a step[^10] | Heels dropped below step | Heels at full plantarflexion | **Medium (B-Tier - insufficient load for intermediate+)** | ① Use step or stair; ② Full heel drop; ③ Progress to single-leg or add load quickly[^10] | Flat floor - zero ROM benefit; insufficient challenge for intermediate lifters without additional load ⚠️[^10] |
| **Jump Rope / Skipping** | Bodyweight | Gastrocnemius, Soleus | Tibialis Anterior | Low | Ankle plantarflexion only (no dorsiflexion under load) | None - no meaningful stretch position | Repeated short plantarflexion impacts | **Low (D-Tier for Hypertrophy)** | ① Better for conditioning than hypertrophy; ② No loaded stretch position = no stretch-mediated hypertrophy; ③ Use for warm-up or conditioning only[^10] | ⚠️ Not a hypertrophy tool - the entire length-tension ROM is absent; replace with any loaded calf raise variation for muscle building[^10] |
| **Wall Calf Stretch (Loaded Eccentric Hold)** | Bodyweight | Gastrocnemius, Soleus (eccentric/isometric) | Achilles Tendon | High | Ankle dorsiflexion - passive stretch produces minimal hypertrophy stimulus vs. loaded eccentric[^14][^15] | Heel on ground, toes up on wall - maximum passive gastrocnemius stretch | N/A (static stretch / isometric) | **Low (C-Tier for Hypertrophy, but A-Tier for ROM)** | ① Best used as mobility work to *increase* ROM for calf raises, not as a primary hypertrophy tool; ② 30-90 second holds; ③ The direct benefit: more dorsiflexion ROM = more loaded stretch in calf raises[^14][^15] | Using this as a substitute for loaded calf training - static stretching alone produces minimal muscle growth; its value is unlocking more range for loaded exercise[^14] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = 'b89ef1ca-39ab-4a3b-afa5-47a2a3374b8f'::uuid AND md5(chunk) = '6f4bf963ae83d7d09d246d5d4162530c';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Key Science Notes',
      chunk = '**The Calf Stretch Position Insight - The Defining Finding:**[^6][^8][^1]

Barbosa et al. 2023 (42 women, 8 weeks, 3x/week) directly compared: (1) Lengthened Partials (bottom half only - heel well below neutral), (2) Full ROM, (3) Shortened Partials (top half only). MRI results:
- **Lengthened Partials: +15.2% medial gastrocnemius, +14.9% lateral gastrocnemius**
- Full ROM: +6.7% medial, +7.3% lateral
- Shortened Partials: +3.4% medial, +6.2% lateral

The implication: pausing at the bottom of the calf raise (full dorsiflexion / maximal stretch under load) is not optional - it is the primary mechanism. Top-of-rep squeezes contribute comparatively little. Programming prescription: emphasize time in the stretched position, slow eccentrics, and deep heel drops above all else.[^8][^1][^6]

**Standing vs. Seated - Directly Resolved:**[^2][^4][^5]

Kinoshita et al. 2023:
- Standing (knee-straight): **+12.4% lateral gastrocnemius, +9.2% medial gastrocnemius, +2.1% soleus** (all significant)
- Seated (knee-bent): **+1.7% lateral gastrocnemius, +0.6% medial gastrocnemius, +2.9% soleus** (only soleus significant)

Conclusion: Standing calf raises are definitively superior for gastrocnemius growth. Seated raises match standing for *soleus* growth but should be added as a secondary exercise, not a replacement. Programming should be standing-first, seated-supplemental - never seated-only.[^4][^5][^2]

**⚠️ Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**

- ⚠️ **Any Calf Raise on Flat Ground (No Step/Platform):** Without a raised surface, the heel cannot drop below neutral - the ankle starts at 0deg dorsiflexion. This is the equivalent of only doing the top half of a curl (shortened partials = +3.4% growth). No step = no hypertrophy-productive ROM. This applies to ALL calf raise variations regardless of equipment[^10][^1][^8]
- ⚠️ **Leg Press Toe Press with Bent Knees:** Bending the knees on the leg press toe press removes the gastrocnemius''s knee-extension lengthening mechanism - directly converting a gastrocnemius exercise to a soleus-only exercise; 12.4% → ~1.7% gastrocnemius growth potential[^5][^2]
- ⚠️ **Seated Calf Raise Prioritized Over Standing:** If a lifter does only seated calf raises due to misunderstanding their purpose, they will produce essentially zero gastrocnemius growth (0.6%) while spending full calf volume on soleus only; this is the single most common programming error in calf training[^2][^4][^5]
- ⚠️ **Donkey Calf Raise Without Hip Hinge:** Performing the donkey calf raise with upright torso removes the hip hinge that provides the extra gastrocnemius-origin stretch - converting it to a standard standing calf raise with an awkward setup[^11][^12]
- ⚠️ **Shortened Partial Calf Raises as Primary Volume:** Training only the top half of the calf raise (contracted position) produces the weakest hypertrophic response across all ROM options (+3.4%) - directly opposing the most effective stimulus (bottom/lengthened position)[^1][^6][^8]

**Programming Prescription:**

A complete calf program built on current evidence:[^4][^5][^10][^1][^2]
1. **Primary volume:** Standing machine or donkey calf raise - gastrocnemius + soleus, deep heel drop with 2-sec bottom pause
2. **Secondary volume:** Seated calf raise machine - soleus supplementation
3. **ROM technique priority:** Deep heel drop below platform > full ROM > shortened partial; time in stretched position is the #1 technique variable
4. **Load range:** 6-30 rep ran...',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = 'd2118f80-ecae-45ff-bb5b-9aec61577828'::uuid AND md5(chunk) = '453b241f7c49becd7425d8ea84475da7';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: SFR Quick Reference - Exercises Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Bang for Buck** | Machine Chest Press (Converging) | High | Loaded stretch + easy overload + constant tension[^22] |
| **S** | Seated Cable Fly (Incline Bench) | High | Deep pec stretch with constant cable tension[^32][^22] |
| **S** | Pec Deck Machine Fly | High | Maximum horizontal adduction arc under load[^35][^37] |
| **A - Excellent** | Flat Dumbbell Bench Press | High | Below-rib-cage loaded stretch advantage[^8][^14] |
| **A** | Incline Dumbbell Bench Press | High | Clavicular head + deep DB stretch[^25][^22] |
| **A** | Flat Dumbbell Fly | High | Maximum eccentric stretch for sternal pec[^9][^5] |
| **A** | Incline Dumbbell Fly | High | Clavicular head isolation with deep stretch[^26][^25] |
| **A** | Chest Dip (Weighted, Forward Lean) | High | Costal head, maximal loaded stretch, compound[^17][^14] |
| **A** | Standing Cable Fly (Mid) | High | Constant tension + deep stretch + crossbody adduction[^29][^22] |
| **A** | Cable Crossover (Cross-Body) | High | Full ROM including terminal adduction past midline[^29][^24] |
| **A** | Barbell Bench Press (Wide) | High | High load + full ROM compound movement[^8][^42] |
| **A** | Incline Barbell Bench Press | High | Clavicular head + heavy load potential[^19][^20] |
| **A** | Low-to-High Cable Fly | High | Upper pec bias with constant tension[^29][^30] |
| **A** | High-to-Low Cable Fly | High | Lower/costal pec bias with constant tension[^29][^30] |
| **B - Good** | Incline Machine Chest Press | High | Guided groove for clavicular head work[^20][^38] |
| **B** | Smith Machine Bench Press | High | Stability advantage; good hypertrophy tool[^34][^22] |
| **B** | Deficit Push-Up | Medium-High | Enhanced stretch vs. floor push-up[^5][^14] |
| **B** | Decline Dumbbell Fly | Medium-High | Costal head isolation[^23][^20] |
| **B** | Cable Press-Around | High | Unique fiber recruitment through terminal adduction[^40][^22] |
| **C - Moderate** | Decline Barbell Bench Press | Medium | Lower chest with reduced ROM vs. DB variant[^20][^22] |
| **C** | Dumbbell Pullover | Medium | Overhead costal stretch but poor pec isolation[^15][^22] |
| **C** | Assisted Dip Machine | Medium-High | Lower chest access without dip skill barrier[^41][^17] |
| **C** | Standard Push-Up | Medium | Floor limits stretch; easy to scale volume[^5][^14] |
| **D - Lower Priority** | Barbell Floor Press | Low | No loaded stretch; strength/tricep tool only[^22] |
| **D** | Weighted Push-Up (no deficit) | Medium | Load without depth improvement ⚠️[^14][^22] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '3afa7df3-50cb-44ab-a388-2069b5bc0318'::uuid AND md5(chunk) = '15fbdf034e2fe0e676bbb78fe8017355';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Standard Push-Up** | Bodyweight | Pec Major (Sternal) | Ant. Deltoid, Triceps, Serratus | Medium | Floor limits shoulder horizontal abduction - chest hits floor[^5][^14] | Chest to floor (elbows at ~90deg, ~100deg horizontal abduction) | Arms fully extended | **Medium (C-Tier)** | ① Hands slightly wider than shoulder-width; ② Full chest-to-floor contact; ③ Elbows at 45deg (not 90deg)[^5][^14] | Partial ROM - stopping before chest reaches floor eliminates the only loaded stretch available ⚠️[^14] |
| **Deficit Push-Up** | Bodyweight + Handles/Plates | Pec Major (Sternal) | Ant. Deltoid, Triceps, Serratus | High | Shoulder horizontal abduction - handles allow below-floor depth, the key upgrade[^5][^14] | Chest drops below hand level (~110-120deg horizontal abduction) | Arms fully extended | **Medium-High** | ① Use push-up handles, plates, or parallettes; ② Drop chest 3-4 inches below handle height; ③ Pause 1 sec at deepest stretch[^5][^14] | Not going low enough negates the entire advantage over standard push-up ⚠️[^5] |
| **Weighted Push-Up** | Bodyweight + Weight Plate | Pec Major (Sternal) | Ant. Deltoid, Triceps, Serratus | Medium | Same as standard push-up - floor still limits depth[^14][^22] | Chest to floor with added load | Arms extended, additional load on back | **Medium** | ① Plate centered on T-spine; ② Partner places/removes weight; ③ Same cues as standard push-up[^14][^22] | ⚠️ Weight without increased depth only adds load - does not improve stretch position; combine with deficit for best SFR |
| **Chest Dip (Forward Lean)** | Parallel Bars | Pec Major (Costal/Lower Sternal) | Triceps, Ant. Deltoid | High | Shoulder flexion - dip depth set by shoulder mobility[^41][^17][^14] | Full depth with 15-20deg forward lean, elbows at ~100deg (~120deg shoulder flexion) | Arms locked, slight forward lean maintained | **High (A-Tier)** | ① Lean torso forward 15-20deg; ② Elbows flare slightly outward; ③ Lower until shoulders are at or below elbow height[^17][^14] | Upright torso = tricep dip not chest dip; ⚠️ not descending to full stretch point eliminates costal head loaded stretch[^41][^17] |
| **Banded Push-Up** | Resistance Band | Pec Major (Sternal) | Ant. Deltoid, Triceps | Medium | Floor still limits depth; band adds resistance in lengthened position if anchored correctly[^22] | Chest to floor with band-added tension at bottom | Arms extended, band provides accommodating resistance | **Medium (B-Tier)** | ① Band across upper back anchored to hands; ② Max tension at chest-floor contact; ③ Explosive concentric[^22] | Band providing most resistance at top (contracted position) - defeats stretch-emphasis; anchor for bottom-end loading ⚠️[^22] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '79cf87c6-f3bf-49bb-9fdb-b357ff6fc9d8'::uuid AND md5(chunk) = '0c95b19f2d9ade4e53c752b6dac567e4';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Exercise Library',
      chunk = '### Barbell Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Flat Barbell Bench Press** | Barbell | Pec Major (Sternal) | Ant. Deltoid, Triceps | Medium | Shoulder horizontal abduction - bar path stops at chest[^8][^9] | Bar touches chest (~90deg shoulder horizontal abduction) | Arms locked out above sternum | **High** | ① Touch chest every rep; ② Retract scapula before unracking; ③ Bar path travels slight arc toward face[^8][^18] | Short ROM - bar bounced off chest, losing 20-30deg of stretch in the lengthened position ⚠️[^8] |
| **Incline Barbell Bench Press** | Barbell | Pec Major (Clavicular) | Ant. Deltoid, Triceps | Medium | Shoulder external rotation + horizontal abduction[^19][^20] | Bar touches upper chest (~30-45deg bench, ~100deg shoulder horiz. abd.) | Arms locked above clavicular head | **High** | ① Set bench 30-45deg; ② Elbows at ~45-60deg flare (not 90deg); ③ Touch sternum-to-collarbone zone[^20][^21] | Bench angle >45deg - shifts to anterior delt; drastically reduces clavicular head stretch ⚠️[^21] |
| **Decline Barbell Bench Press** | Barbell | Pec Major (Costal/Lower Sternal) | Triceps, Ant. Deltoid | Medium-Low | Shorter ROM vs. flat; shoulder horizontal abduction[^20][^22] | Bar touches lower sternum (~80deg shoulder horiz. abd.) | Arms locked above lower chest | **Medium** | ① Secure feet first; ② Bar to lower sternum below nipple line; ③ Controlled eccentric to full touch[^23][^20] | Excessive arch converting decline to pseudo-flat press; also less stretch depth vs. dumbbell variation[^22] |
| **Wide-Grip Flat Barbell Press** | Barbell | Pec Major (Sternal/Mid) | Ant. Deltoid, Triceps (less) | Medium | Shoulder horizontal abduction (wide = slightly more adduction range) | Bar to chest, elbows flared ~75deg | Arms extended, shoulder-width apart | **High** | ① Grip 1.5-2x shoulder width; ② Elbows slightly flared for greater adduction arc; ③ Controlled 3-sec eccentric[^8] | Grip too narrow converts to close-grip press - shifts load to triceps, reduces pec stimulus ⚠️[^24] |
| **Barbell Floor Press** | Barbell | Pec Major (Sternal) | Triceps (dominant), Ant. Deltoid | Low | Floor blocks shoulder horizontal abduction at ~70deg[^22] | Elbows touch floor (~70deg horizontal abduction) | Arms locked overhead | **Low** | ① Used for strength/tricep work, not stretch-mediated hypertrophy; ② Keep scapula retracted; ③ Pause at bottom[^22] | ⚠️ Floor eliminates bottom ROM - nearly zero loaded stretch on pec; low SFR for pure hypertrophy |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = 'ba3666c2-c7cf-40dd-ab29-076f2e36c4df'::uuid AND md5(chunk) = 'd1f866ec4f34d70fd52b8b6d5a8b911f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Chest Exercise Library
### Stretch-Mediated Hypertrophy Edition | Pectoralis Major (All Heads)

> **Science Basis:** This library is built on stretch-mediated / long-muscle-length hypertrophy principles per Milo Wolf, Mike Israetel (RP Strength), and Jeff Nippard. Training the pec at long muscle lengths (deep stretch under load) produces superior or equal hypertrophy vs. contraction-focused training across the current body of evidence. SFR ratings are calibrated per Israetel''s Stimulus-to-Fatigue framework. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = 'd8df5140-9b53-409b-b0ac-21999ffe54c6'::uuid AND md5(chunk) = '9d581d328801e1505398b2d612a00b37';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Flat Dumbbell Bench Press** | Dumbbell | Pec Major (Sternal) | Ant. Deltoid, Triceps | High | Shoulder horizontal abduction (DBs allow below chest level)[^8][^14] | DBs at or below rib cage level (~100-110deg horizontal abduction) | Arms fully extended, DBs above sternum | **High** | ① Allow DBs to travel outside shoulder width past rib cage; ② Retract scapula, chest up; ③ Controlled 3-sec descent to full stretch[^8][^14] | Dumbbells not allowed past rib cage - matches barbell ROM, wasting the key advantage ⚠️[^8] |
| **Incline Dumbbell Bench Press** | Dumbbell | Pec Major (Clavicular) | Ant. Deltoid, Triceps | High | Shoulder external rotation + horizontal abduction[^25][^26] | DBs below shoulder level, elbows slightly behind torso (30-45deg bench) | Arms extended above clavicular head | **High** | ① Bench 30-45deg; ② Lower until elbows are at or slightly below chest height; ③ Neutral or pronated grip[^25][^26] | Over-shortening the eccentric to match barbell depth - eliminates below-chest loaded stretch ⚠️[^22] |
| **Flat Dumbbell Fly** | Dumbbell | Pec Major (Sternal/Mid) | Biceps (stabilizer), Ant. Deltoid | High | Shoulder horizontal abduction - the most stretch-accessible chest exercise with free weights[^9][^5] | Arms abducted to ~160-170deg (elbows level or below bench, arms in a wide arc) | DBs meet over sternum, arms nearly straight | **High** | ① Slight elbow bend (~15-20deg) throughout; ② Pause 1-2 sec in deep stretch; ③ Arc motion - don''t press[^5][^14] | ⚠️ Arms allowed to drop straight = less control at the shoulder and loss of pec tension; also: not going deep enough cuts the primary growth stimulus |
| **Incline Dumbbell Fly** | Dumbbell | Pec Major (Clavicular) | Ant. Deltoid, Biceps (stabilizer) | High | Shoulder horizontal abduction + external rotation[^26][^25] | Arms abducted and slightly below chest level (~30-45deg bench incline) | DBs meet over upper chest | **High** | ① Set bench 30-45deg; ② Lower in arc until elbows are at bench level or slightly below; ③ Think "hugging a barrel"[^26][^25] | Elbows not tracking at bench height - arms drop straight down, loading anterior capsule not pec fibers ⚠️[^26] |
| **Decline Dumbbell Fly** | Dumbbell | Pec Major (Costal/Lower Sternal) | Triceps (stabilizer), Ant. Deltoid | High | Shoulder horizontal abduction (decline changes the shoulder angle at the bottom) | Arms in wide arc, elbows level with bench at ~15-30deg decline | DBs meet over lower chest | **Medium-High** | ① 15-30deg decline; ② Let arms travel wide for full costal head stretch; ③ Pause at deepest stretch[^23][^20] | Bench decline too steep (>30deg) shifts tension toward anterior delt; bottom position rushed ⚠️ |
| **Dumbbell Pullover** | Dumbbell | Pec Major (Costal/Sternal) + Lat | Lat, Serratus, Triceps (long head) | High | Shoulder flexion (uses overhead mobility)[^15][^27] | DB behind head (shoulder at ~160-180deg flexion) | DB returned to over chest | **Medium** | ① Straight arms (slight bend only); ② Stretch arm only as far as shoulder flexion allows; ③ Lead with elbows back over chest[^15][^28] | ⚠️ Elbow flare biases lats over pec - keep slight elbow bend and focus on leading with pec; less pec isolation makes SFR moderate[^22] |
| **Dumbbell Guillot...',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = 'ec1117df-ac53-487c-aacd-ac3cfd087a8b'::uuid AND md5(chunk) = 'd686fd81dabe0109bbc7b65b9bf4d7b0';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
| :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- | :---- |
| **Weighted Crunch (DB or Plate on Chest)** | Dumbbell | Rectus Abdominis | External Obliques | Medium | Spinal flexion - mostly upper lumbar without decline; flat floor limits full extension at bottom\[^6\]\[^3\] | Flat on floor, arms/weight on chest - RA partially lengthened (not full extension) | Spine curled, ribcage toward pelvis | **Medium (B-Tier)** | ① Weight on chest or overhead; ② Full spinal curl - don''t neck-bob; ③ Progress to decline bench to increase stretch ROM\[^6\]\[^3\] | ⚠️ Neck-bobbing (head only, no spinal curl) - pure neck movement with zero RA involvement; also: flat floor limits how lengthened the RA can be vs. decline\[^3\] |
| **Dumbbell Side Bend** | Dumbbell | External Obliques, Internal Obliques (ipsilateral) | Quadratus Lumborum | Medium-High | Lateral spinal flexion - side bend range determines oblique stretch vs. contraction\[^9\] | Torso tilting toward DB (lateral flexion toward weight) - contralateral obliques at stretch | Torso tilting away from DB - ipsilateral obliques at full contraction | **Medium-High (B-Tier)** | ① Controlled lateral tilt to both sides - stretch is when tilting TOWARD the weight; ② Full ROM - controlled stretch side; ③ Keep movement in the frontal plane (no rotation)\[^9\] | ⚠️ Using two DBs simultaneously - each side works against the other''s gravity, eliminating the stretch-to-contract ROM the exercise requires; must use single DB\[^9\] |
| **Dumbbell Russian Twist (Weighted)** | Dumbbell | External Obliques, Internal Obliques (rotation) | Rectus Abdominis | Medium | Thoracic rotation ROM \+ seated balance; DB held with extended arms increases lever arm\[^9\]\[^10\] | Torso twisted to opposite side from DB - obliques at stretch | Torso twisted toward DB - obliques contracted | **Medium (B-Tier)** | ① Arms extended (harder) or bent (easier); ② Touch DB to floor on each side for full rotation ROM; ③ Feet elevated for more RA involvement\[^9\]\[^10\] | Not reaching floor with DB on each side - short ROM reduces oblique stretch and contraction range ⚠️\[^9\] |
| **Dumbbell Rollout (DB on Floor)** | Dumbbell | Rectus Abdominis (anti-extension) | Lats, Serratus Anterior | High | Shoulder flexion \+ thoracic extension - same mechanism as barbell rollout; uses hex dumbbells\[^2\]\[^7\] | Arms fully extended overhead - RA at maximum anti-extension stretch | Arms at 90deg in front | **High (A-Tier)** | ① Use hex DBs; ② Same lumbar-neutral principle as barbell rollout; ③ Progress distance gradually\[^2\]\[^7\] | Same lumbar hyperextension error as barbell rollout ⚠️\[^2\] |
| **Dumbbell Woodchop (Single DB, Both Hands)** | Dumbbell | External Obliques, Internal Obliques | Rectus Abdominis, Glutes | High | Thoracic rotation ROM - DB provides gravity-based resistance; less smooth than cable\[^9\]\[^10\]\[^12\] | Arms reaching to DB position diagonally | Arms pulled through diagonal arc | **Medium-High (B-Tier - Cable preferred for constant tension)** | ① Full diagonal arc - high to low OR low to high; ② Arms extended throughout; ③ T-spine rotation, not hip rotation\[^9\]\[^12\] | Hip rotation instead of thoracic rotation - glutes dominate instead of obliques ⚠️\[^9\] |

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '068a9baa-8c95-4243-bb8b-07a943a0b893'::uuid AND md5(chunk) = '625e6750844705216dc97d9f2886eae2';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: SFR Quick Reference - Core Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
| :---- | :---- | :---- | :---- |
| **S - Best Overall** | Cable Crunch (Kneeling, Rope) | High | Best progressive overload \+ full spinal flexion ROM \+ loaded stretch\[^3\]\[^4\] |
| **S** | Ab Wheel Rollout | High | Maximum RA anti-extension load in fully lengthened position\[^1\]\[^2\]\[^7\] |
| **S** | Hanging Leg Raise (Straight Leg) | High | Best lower RA \+ hip flexor activation; full hip-to-ankle load\[^6\]\[^9\] |
| **S** | Dragon Flag | High | Most advanced - extreme anti-extension overload for RA (advanced only)\[^6\]\[^1\] |
| **A - Excellent** | Cable Woodchop (High-to-Low) | High | Best oblique rotational exercise with constant tension\[^9\]\[^10\]\[^12\] |
| **A** | Oblique Cable Crunch | High | Best loaded lateral oblique isolation\[^6\]\[^13\]\[^9\] |
| **A** | Decline Weighted Sit-Up | High | Full RA stretch via decline \+ progressive load\[^6\]\[^16\] |
| **A** | Roman Chair Sit-Up (Loaded) | High | Full RA stretch from hip-secured position below horizontal\[^6\] |
| **A** | Ab Crunch Machine | High | Cam resistance curve; full ROM stretch at start\[^6\]\[^3\] |
| **A** | Captain''s Chair Leg Raise (Weighted) | High | Lower RA \+ hip flexor with progressive load\[^6\]\[^9\] |
| **A** | Cable Woodchop (Low-to-High) | High | Complementary oblique diagonal\[^13\]\[^9\]\[^12\] |
| **A** | Hanging Knee Raise | High | Best starting point before straight leg\[^6\]\[^9\] |
| **A** | V-Up | High | Full bodyweight RA ROM - both ends simultaneously\[^6\] |
| **A** | Bicycle Crunch | Medium-High | Best oblique \+ RA combined bodyweight exercise\[^6\]\[^9\] |
| **A** | Standing Cable Crunch (Bent Over) | High | Heavier load capacity than kneeling; hip hinge adds stretch\[^13\]\[^3\] |
| **A** | Cable Seated Crunch (Bench) | High | Hip-flexion cheat eliminated\[^13\]\[^3\] |
| **A** | Barbell Rollout | High | Heavy rollout with barbell - more load than ab wheel\[^2\]\[^7\] |
| **B - Good** | Dumbbell Rollout | High | Good rollout substitute\[^2\]\[^7\] |
| **B** | Weighted DB Crunch | Medium | Less load than cable/machine; decline version preferred\[^6\]\[^3\] |
| **B** | Dumbbell Side Bend (Unilateral) | Medium-High | Good lateral oblique stretch\[^9\] |
| **B** | Dumbbell Woodchop | Medium-High | Good oblique tool; cable preferred\[^9\]\[^12\] |
| **B** | Hollow Body Rock | Medium | Isometric RA and TVA\[^21\] |
| **B** | Cable Pallof Press | Medium | Best TVA / anti-rotation tool\[^14\]\[^15\] |
| **C - Moderate** | Russian Twist (Weighted DB) | Medium | Oblique rotation; ROM is shorter without full floor-touch\[^9\] |
| **C** | Bodyweight Crunch | Low-Medium | No progressive overload; replace with weighted version\[^6\] |
| **C** | Plank | Low-Medium | Anti-extension isometric; requires significant modification to be hypertrophy-productive\[^21\] |
| **C** | L-Sit | Medium | Isometric hip flexor \+ RA; lower hypertrophy ceiling\[^6\] |

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '36ffb274-8e2c-486d-85e0-22e91a734a84'::uuid AND md5(chunk) = 'fe8d41b230d7c1785c99c585a269268b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Core Exercise Library

### Stretch-Mediated Hypertrophy Edition | Rectus Abdominis, External Obliques, Internal Obliques, Transverse Abdominis, Erector Spinae

**Critical Science Context - Core Hypertrophy vs. Core Stability:** The core has a dual function: (1) **spinal flexion/rotation** (hypertrophy-oriented: rectus abdominis, obliques) and (2) **anti-extension / anti-rotation** (stability-oriented: transverse abdominis, multifidus). For ROMRx +Bodybuilding purposes, this library prioritizes exercises that drive **visual hypertrophy** of the rectus abdominis and obliques via loaded spinal flexion and rotation. Stability/anti-extension exercises (planks, Pallof press, ab wheel) are included because they train the rectus abdominis in a highly *lengthened position under maximal anti-extension tension* - which may produce superior hypertrophy despite not being flexion-based. The loaded cable crunch is the most direct parallel to other muscle group compound movements: it provides consistent progressive overload, full spinal flexion ROM, and a peak-to-stretch gradient that machines cannot easily replicate. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.\[^1\]\[^2\]\[^3\]\[^4\]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '3c6ff054-9f45-4595-94e2-9b581b914753'::uuid AND md5(chunk) = 'b69bf5bf4881b9a07871ee599d9c33ff';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: ROM Hierarchy for Core - Top 5 Limiters',
      chunk = 'Ranked by severity of impact on **hypertrophic stimulus**:

| Rank | ROM Limiter | Joint / Movement | Muscle Affected | Impact on Hypertrophy | Most Affected Exercises |
| :---- | :---- | :---- | :---- | :---- | :---- |
| **1** | **Spinal Flexion Range (Lumbar \+ Thoracic)** | Lumbar / thoracic spine | Rectus Abdominis | **Critical** - the rectus abdominis shortens maximally during full spinal flexion (ribcage to pelvis); any limitation in lumbar/thoracic flexion ROM directly reduces how much the rectus abdominis can contract; performing crunches with minimal spinal curl (neck-bob crunches, no lumbar involvement) produces a fraction of the stimulus of full spinal flexion\[^3\]\[^4\]\[^5\] | Cable Crunch, Machine Crunch, Decline Sit-Up, Weighted Crunch, Ab Wheel Rollout |
| **2** | **Hip Flexor Flexibility (Pelvis Position / Anterior Tilt)** | Coxofemoral joint \+ pelvis | Rectus Abdominis, Lower Obliques | **High** - stiff hip flexors lock the pelvis into anterior tilt (arched lower back), shortening the rectus abdominis at its origin and reducing achievable spinal flexion ROM; this is the primary mechanism causing "lower ab" weakness in people with stiff hip flexors\[^6\]\[^3\] | Hanging Leg Raise, Cable Crunch, Decline Sit-Up, Reverse Crunch |
| **3** | **Shoulder Flexion / Thoracic Extension (Ab Wheel / Rollout)** | Glenohumeral joint \+ T-spine | Rectus Abdominis (anti-extension), External Obliques | **High** - the ab wheel rollout places the rectus abdominis in its most *lengthened* position under load (arms overhead, hips extended); less shoulder flexion or thoracic extension caps how far the rollout can extend, directly limiting the loaded stretch depth\[^1\]\[^2\]\[^7\]\[^8\] | Ab Wheel Rollout, Barbell Rollout, TRX Fallout, Dragon Flag |
| **4** | **Rotational Thoracic ROM (Trunk Rotation)** | T-spine rotation | External Obliques, Internal Obliques | **Medium-High** - oblique fiber orientation runs diagonally; less thoracic rotation restricts how far rotational exercises (woodchops, cable rotations, bicycle crunches) can travel; cutting the rotation range short removes the oblique''s fully shortened contracted position\[^9\]\[^10\]\[^11\]\[^12\] | Cable Woodchop, Russian Twist, Bicycle Crunch, Cable Rotation |
| **5** | **Hip Flexion Depth (Hanging / Leg Raise ROM)** | Coxofemoral joint | Rectus Abdominis (lower fibers), Hip Flexors, Obliques | **Medium** - hanging leg raises and reverse crunches are the best lower ab / hip flexion loading tools; less hip flexion (hip flexor weakness, not hip flexor stiffness) stops reaching full hip flexion (pelvis posteriorly tilted and thighs at or past parallel), directly reducing lower rectus abdominis peak contraction\[^6\]\[^9\] | Hanging Leg Raise, Captain''s Chair Raise, Reverse Crunch, V-Up |

---',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '6439c9eb-db4d-4407-90d5-ba67def1ddf6'::uuid AND md5(chunk) = '4b139314f66c851e56f15829083a4092';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Forearms Exercise Library
### Stretch-Mediated Hypertrophy Edition | Flexors (FCR, FCU, FDS, FDP) · Extensors (ECR, ECU, ED) · Brachioradialis · Pronator Teres · Supinator

> **Critical Anatomy Context - The Forearm Is Three Separate Muscles Groups:** Unlike most body parts in this series, "forearms" contains three functionally distinct muscle populations that require different exercises: **(1) Wrist Flexors** (flexor carpi radialis/ulnaris, flexor digitorum superficialis/profundus) - trained with wrist flexion; **(2) Wrist Extensors** (extensor carpi radialis/ulnaris, extensor digitorum communis) - trained with wrist extension; **(3) Brachioradialis** - trained with elbow flexion in neutral-to-pronated forearm position (hammer curl / reverse curl). These three groups have separate MEV/MRV landmarks and can be trained on the same day or split without issue. The most frequent hypertrophy programming error is training only one of the three (most commonly only brachioradialis via hammer curls) and neglecting wrist flexion/extension entirely. A critical Israetel/RP insight: **the standard bench wrist curl produces active insufficiency at peak contraction before wrist ROM is exhausted** - the cable wrist curl is mechanically superior because it maintains resistance at the lengthened (bottom stretch) position where gravity provides none. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '0bbe315a-9618-40f8-bade-3bfb185ab460'::uuid AND md5(chunk) = 'cd27876ee92bc1c19146a09a864e4311';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Dumbbell Wrist Curl (One-Hand, on Bench)** | Dumbbell | Wrist Flexors (FCR, FCU, FDS) | Pronator Teres | High | Wrist flexion - same gravity limitation as barbell bench version; single DB allows better wrist ROM and can be loaded unilaterally[^1][^13][^4] | Wrist dropped fully, fingers open, DB in fingertips | Wrist fully flexed, fingers curled firmly around DB | **High (A-Tier)** | ① Forearm flat on thigh or bench; ② DB in fingertips at bottom; ③ Single-arm allows focus on full ROM quality[^1][^13][^4] | ⚠️ DB starting in palm (closed fist) - removes finger flexor contribution and reduces full ROM by ~40%[^1][^13] |
| **Dumbbell Standing Wrist Curl** | Dumbbell | Wrist Flexors (FCR, FCU) | FDS, Pronator Teres | High | Wrist flexion; standing version offers more consistent tension profile than bench variation[^1][^13] | DB in fingertips, wrist dropped - same limitation as bench: no gravity at stretch | Wrist fully flexed at top | **High (A-Tier per RP)** | ① Arms at sides, DB in fingertips at bottom; ② Curl fingers then wrist; ③ Progress consistently - this is Nippard''s S-Tier wrist curl variation[^14][^4][^15] | Same fingertip-to-fist ROM truncation ⚠️[^1][^13] |
| **Dumbbell Hammer Curl** | Dumbbell | Brachioradialis, Brachialis | Biceps Brachii, Wrist Flexors | High | Elbow flexion 0-130deg; neutral grip (palms facing body) maintained throughout[^2][^12][^6] | Arm fully extended, neutral grip - brachioradialis at full length | Elbow fully flexed, DB at shoulder height | **High (S-Tier per Nippard)** | ① Neutral grip (palms facing each other) - do NOT supinate; ② Full arm extension at bottom; ③ Control the eccentric - 2-sec lower[^2][^12][^14] | ⚠️ Wrist supinating at top - shifts stimulus from brachioradialis to biceps; very common; the neutral wrist is the entire mechanism of this exercise[^2][^12] |
| **Dumbbell Reverse Curl** | Dumbbell | Brachioradialis, Wrist Extensors | Brachialis, Biceps Brachii | High | Elbow flexion + maintained pronation[^2][^5] | Arms fully extended, pronated grip | Elbow fully flexed, pronated | **High (A-Tier)** | ① Pronated grip throughout; ② Straight wrist; ③ EZ bar or DB - DB allows independent wrist angle per arm[^2][^5] | Wrist flexing mid-rep ⚠️[^2][^5] |
| **Dumbbell Pronation/Supination (Elbow at 90deg)** | Dumbbell | Pronator Teres (pronation phase), Supinator (supination phase) | Brachioradialis | High | Full forearm rotation arc - hold at end of each position briefly[^8][^9][^16] | Fully supinated (palm up) - pronator teres at stretch | Fully pronated (palm down) - pronator teres at peak contraction | **Medium-High (B-Tier)** | ① Elbow fixed at 90deg, forearm unsupported; ② Full supination to full pronation arc - windshield wiper motion; ③ Slow and controlled - momentum defeats the exercise[^8][^9][^16] | Short arc (only going to neutral from either end) - removes stretch position of either pronator teres or supinator ⚠️[^8][^9] |
| **Dumbbell Reverse Wrist Curl (One-Hand, on Bench)** | Dumbbell | Wrist Extensors (ECR, ECU, ED) | Pronator Teres | High | Wrist extension - pronated forearm on bench, wrist over edge[^2][^11] | Wrist dropped fully (flexed) - extensors at maximum stretch | Wrist fully extended (raised), knuckles up | **High (A-T...',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '7ff6feb2-e702-4375-b2c5-e1a7c02722a5'::uuid AND md5(chunk) = '4cf50056d8da06101f4c9e940fc5d382';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Exercise Library',
      chunk = '### Cable Exercises

| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Cable Wrist Curl (One-Hand, Low Pulley)** | Cable | Wrist Flexors (FCR, FCU, FDS, FDP) | Pronator Teres | High | Wrist flexion - cable attachment allows tension at the fully extended (stretched) wrist position, resolving the primary deficiency of gravity-based wrist curls[^2] | Wrist fully extended (dropped), fingers open, cable pulling hand downward - flexors at maximum loaded stretch | Wrist fully flexed, fist closed, forearm pronated | **High (S-Tier - Best Forearm Flexor Exercise per Israetel)** | ① Stand with back to low cable, arm at side; ② Start: open fingers fully and let wrist extend fully toward floor; ③ Curl: close fingers first, then flex wrist to full contraction[^2][^4] | ⚠️ Not opening fingers at the bottom - starts rep from partial wrist extension, removing the fully loaded stretch the cable uniquely provides; also: too heavy a load shortens the ROM[^2] |
| **Cable Reverse Wrist Curl (One-Hand, Low Pulley)** | Cable | Wrist Extensors (ECR, ECU, ED) | Pronator Teres, Anconeus | High | Wrist extension - cable maintains tension at flexed (dropped) wrist - the stretch for extensors[^2] | Wrist fully flexed (dropped) - extensors fully lengthened under cable tension | Wrist fully extended (raised), knuckles up | **High (A-Tier - Best Extensor Exercise)** | ① Forearm pronated (palm down) on support; ② Full wrist drop at bottom; ③ Curl knuckles up to full wrist extension[^2][^11] | Not reaching full wrist drop at bottom - partial ROM removes extensor stretch position ⚠️[^2] |
| **Cable Hammer Curl (Rope, Low Pulley)** | Cable | Brachioradialis (primary), Brachialis | Biceps Brachii, Wrist Flexors | High | Elbow flexion 0-130deg + neutral forearm rotation throughout; rope maintains constant tension profile vs. dumbbell[^2][^12] | Arm fully extended at bottom - brachioradialis at full length | Elbow fully flexed (~130deg), neutral grip at shoulder height | **High (S-Tier)** | ① Neutral grip (palms facing each other) throughout - do NOT supinate; ② Full arm extension at bottom; ③ Rope allows slight wrist curl at top for added brachioradialis peak contraction[^2][^12] | ⚠️ Supinating the wrist at top - shifts load to biceps brachii and reduces brachioradialis stimulus; also: elbows flaring removes elbow flexion axis[^2][^12] |
| **Cable Reverse Curl (Straight Bar or EZ Attachment)** | Cable | Brachioradialis, Wrist Extensors | Brachialis, Biceps Brachii | High | Elbow flexion + pronated forearm - pronation reduces biceps mechanical advantage and maximizes brachioradialis and extensor demand[^2][^5] | Arm fully extended, pronated grip - brachioradialis and extensors at full length | Elbow at full flexion, pronated grip maintained | **High (A-Tier)** | ① Pronated (overhand) grip; ② Keep wrist straight - no wrist flexion cheat; ③ Control the eccentric to maximize loaded stretch[^2][^5] | ⚠️ Wrist flexing under load - partial wrist curl converts some brachioradialis demand to wrist flexor; also: elbow flare at top shortens the ROM[^2][^5] |
| **Cable Wrist Roller (Rope Wind)** | Cable | Wrist Flexors AND Extensors (alternating), Pronator Teres, Supinator | Brachioradialis, Grip | High | Full pronation-to-supination arc with added wrist flexion-extension; the cable ro...',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '9f4ec3a0-02b7-44c2-bc0e-aba2aeb04585'::uuid AND md5(chunk) = '255a26f1f1e9f95a1c12a80383a95ee6';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: SFR Quick Reference - Hamstrings & Glutes Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | Muscle | SFR | Key Strength |
|---|---|---|---|---|
| **S - Best Exercise** | Seated Leg Curl (Reclined) | Hamstrings | High | Lengthened position at BOTH joints (hip flexed + knee extended start)[^11][^4][^5] |
| **S** | Machine Hip Thrust (Glute Drive) | Glute Max | High | Best glute isolation machine; easy heavy overload[^2][^3] |
| **S** | Machine Hip Abduction | Glute Med | High | Best upper glute exercise; loaded stretch to full adduction[^2][^3][^17] |
| **S** | 45deg Back Extension (Loaded) | Glute Max + Ham | High | Full hip hinge ROM + loaded glute-hamstring stretch[^17][^23][^24] |
| **S** | Smith Machine Lunge (Front-Foot Elevated) | Glute Max | High | Front-foot elevation creates deepest glute loaded stretch in any lunge[^3][^17] |
| **A - Excellent** | Romanian Deadlift (Barbell) | Hamstrings + Glute Max | High | Heavy loaded hamstring/glute stretch; foundational compound[^9][^10] |
| **A** | Nordic Hamstring Curl | Biceps Femoris LH | High | Massive bi-articular eccentric overload in lengthened position[^26][^27][^28] |
| **A** | GHD Hip Extension | Glute Max + Hamstrings | High | Deepest loaded hip hinge position available[^1][^22] |
| **A** | Dumbbell Bulgarian Split Squat | Glute Max | High | Deep glute stretch + unilateral ROM freedom[^2][^3][^17] |
| **A** | Dumbbell Walking Lunge | Glute Max | High | S-Tier per Nippard - full stride/depth requirement[^3] |
| **A** | Dumbbell Step-Up | Glute Max | High | Highest glute EMG activation in research[^2][^18] |
| **A** | Dumbbell Single-Leg RDL | Hamstrings + Glute Max | High | Full uni hamstring/glute stretch; contralateral load advantage[^16][^10] |
| **A** | GHD Hamstring Curl | All Hamstrings | High | Simultaneous hip hinge + knee flexion - unique dual-joint loading[^1][^14] |
| **A** | Cable Kickback | Glute Max | High | Full hip extension arc under constant cable tension[^3][^19][^20] |
| **A** | Single-Leg DB Hip Thrust | Glute Max | High | S-Tier per Nippard for glute isolation[^3] |
| **B - Good** | Prone Leg Curl | Hamstrings | Medium-High | Good secondary curl; lower stretch than seated[^11][^21][^4] |
| **B** | Barbell Hip Thrust | Glute Max | High | Study reported +9.3% glute growth add-on to compound programs[^18][^6] |
| **B** | Barbell Back Squat (Glute focus) | Glute Max | High | Compound; similar glute growth to hip thrust at depth[^6][^7] |
| **B** | Cable Pull-Through | Glute Max + Hamstrings | High | Hip hinge pattern; good teaching tool for posterior chain[^2][^3] |
| **C - Moderate** | Sumo Deadlift | Glute Max + Adductors | Medium-High | Good glute/adductor builder; set by adductor flexibility[^1][^3] |
| **C** | Dumbbell Hip Thrust (Bilateral) | Glute Max | Medium | Load limitation reduces SFR vs. machine/barbell[^2][^3] |
| **C** | Glute Bridge (Bodyweight) | Glute Max | Low-Medium | No load ceiling; better replaced by any loaded variant[^2][^3] |
| **D - Lower Priority** | Donkey Kick | Glute Max | Low | No overload potential; replace with cable kickback[^3] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '1b0da3dc-912b-49bd-b783-7ade3458d647'::uuid AND md5(chunk) = '48b44f0495baa526418cdaf875bc8ea3';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library
### Stretch-Mediated Hypertrophy Edition | Biceps Femoris (Long/Short Head), Semitendinosus, Semimembranosus, Gluteus Maximus, Gluteus Medius, Gluteus Minimus

> **Science Basis:** The posterior chain requires a split programming approach because hamstrings and glutes have fundamentally different ROM requirements and respond to different loading patterns. **Hamstrings are bi-articular** - they cross both the hip and knee - meaning full hamstring length requires *simultaneous hip flexion AND knee extension*. **Hip thrusts do not cause hamstring hypertrophy** per Plotkin et al. 2023. The seated leg curl produces **14.1% total hamstring hypertrophy vs. 9.3% for the prone leg curl** due to the lengthened hip position. For **glutes**, both hip thrusts and squats produce similar gluteus maximus hypertrophy, but the hip thrust produces ~75% more glute activation at matched loads. SFR ratings calibrated per Israetel''s framework and Nippard''s 2025 glute tier list. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7][^8]

***',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '43dbd8db-d6a3-4656-9e7a-e8816e0791f2'::uuid AND md5(chunk) = '2d8b5e172c0540abfe220e12c15ef468';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Exercise Library - Cable Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Cable Kickback (Hip Extension)** | Cable | Gluteus Maximus | Glute Med (minor), Hamstrings (minor) | Medium-High | Hip extension ROM; cable height determines tension curve[^3][^19][^20] | Leg forward at hip-level (~90deg hip flexion), cable attached at ankle - glute at full stretch | Leg extended behind body, hip at full extension - 1-2 sec glute squeeze | **High (A-Tier)** | ① Lean torso 45-60deg forward (not upright) for consistent cable tension arc; ② Arc leg back-and-up (not pure kickback); ③ Squeeze glute at top - don''t hyperextend lumbar[^3][^19][^20] | ⚠️ Upright torso creates tension only at end-range; most of the ROM is unloaded; also: "kicking" vs. "swinging back in an arc" recruits quad instead of glute[^20] |
| **Cable Pull-Through (Hip Hinge)** | Cable | Gluteus Maximus, Biceps Femoris LH | Adductor Magnus, Spinal Erectors | High | Hamstring flexibility + hip hinge depth; cable at low pulley between legs[^2][^3] | Full hip hinge forward, arms reaching through legs, cable at low pulley - glute and hamstring at max stretch | Standing, full hip extension, glutes squeezed | **High (B-Tier)** | ① Stand far enough from cable for resistance at bottom of hinge; ② Hip hinge (not knee bend); ③ Drive hips forward, glutes contract at lockout[^2][^3] | Short hip hinge (torso doesn''t reach parallel) - removes glute/hamstring loaded stretch; converts to a mini hip extension ⚠️[^2] |
| **Cable Hip Abduction (Glute Med)** | Cable | Gluteus Medius, Gluteus Minimus | TFL, Glute Max (minor) | Medium | Hip abduction - set by adductor flexibility and cable angle[^2][^3] | Working leg crossed in front of standing leg (~20deg hip adduction) - glute med fully stretched | Working leg raised to 45-60deg hip abduction - glute med fully contracted | **Medium-High (B-Tier per Nippard)** | ① Slight torso lean away from cable; ② Lead with heel abduction - not knee; ③ Controlled eccentric to adducted starting position[^2][^3] | Not reaching the adducted crossed-leg starting position - misses the loaded stretch for the glute med ⚠️[^3] |
| **Cable RDL (Low Pulley)** | Cable | Biceps Femoris LH, Semitendinosus, Glute Max | Spinal Erectors, Adductor Magnus | High | Hamstring flexibility - same hip hinge limitation as barbell; cable provides constant tension[^1][^9] | Full hip hinge, cable at low pulley - hamstrings at stretch; constant tension maintained | Standing, full hip extension | **High (A-Tier)** | ① Low pulley, bar or rope; ② Hip hinge identical to barbell RDL; ③ Constant tension is the unique advantage - maintain cable tension at top[^1][^9] | Hamstring flexibility limitation identical to barbell variant - ROM set by neutral-spine threshold ⚠️[^9] |
| **Cable Standing Hip Extension (Glute Focused)** | Cable | Gluteus Maximus | Hamstrings (long head), Glute Med | Medium | Hip flexion at stretch (forward lean position) + hip extension range[^2][^19] | Leg at ~90deg hip flexion (thigh horizontal forward), cable at ankle - glute fully loaded in stretch | Leg extended behind at ~20-30deg hip hyperextension | **Medium-High** | ① Lean torso forward at 45deg for consistent cable tension; ② Straight leg extension (not bent knee kickback); ③ Glute squeeze + 1-sec hold at extension[^2][^19] | Bent ...',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '44724646-06c8-4868-bd68-8ad4b6f87aef'::uuid AND md5(chunk) = '005cb42c930da4c708fd266de30c88fe';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Exercise Library - Bodyweight Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Nordic Hamstring Curl** | Bodyweight | Biceps Femoris LH, Semitendinosus | Semimembranosus, Gastrocnemius, Glutes (stabilizer) | High | Knee flexion through full ROM - bodyweight provides massive eccentric load at the lengthened position[^26][^27][^28] | Knees at full extension (body leaning far forward, horizontal or below) - hamstrings at maximum eccentric stretch | Upright kneeling, knees fully flexed | **High (A-Tier for Biceps Femoris LH)** | ① Eccentric-only first (lower to floor, stand up); ② Hips stay extended throughout - no hip flexion; ③ Progress to full concentric only after ~8 reps of full eccentric[^26][^27][^28] | ⚠️ Hips flexing during the descent - unloads the bi-articular hamstrings at the hip; the hips must stay fully extended to maintain full hamstring length during the eccentric[^1][^27] |
| **Glute Bridge (Bodyweight)** | Bodyweight | Gluteus Maximus | Glute Med/Min, Hamstrings, Erectors | Medium | Hip extension ROM - no external load limits hypertrophy potential significantly[^2][^3] | Hips at floor, ~90deg hip flexion | Hips extended, pelvis posteriorly tilted, glutes contracted | **Low-Medium (C-Tier)** | ① Same glute cues as hip thrust; ② Posterior pelvic tilt at top; ③ Progress to loaded barbell hip thrust when bodyweight becomes easy[^2][^3] | Hyperextending lumbar at the top instead of posteriorly tilting pelvis - removes peak glute contraction ⚠️[^2] |
| **Bodyweight Bulgarian Split Squat** | Bodyweight | Gluteus Maximus, Vasti | Glute Med, Hip Flexors | High | Hip flexion depth - same ROM as loaded version but without external load[^2][^3] | Same as dumbbell version - front leg deep, rear hip near full extension | Front leg standing, full hip extension | **Medium** | ① Front-foot elevation if available; ② Full depth - rear knee grazes floor; ③ Good warm-up/technique primer before loaded version[^2] | Same depth error as loaded version ⚠️[^2] |
| **Donkey Kick (Hip Extension)** | Bodyweight | Gluteus Maximus | Glute Med (minor), Hamstrings (minor) | Medium | Hip extension range - very low load capacity; ROM is decent but overload is the primary issue[^3] | Leg forward at 90deg hip flexion | Leg extended behind at hip extension | **Low (D-Tier per Nippard)** | ① Bend knee 90deg and kick heel toward ceiling; ② Glute contraction at top; ③ Better replaced by cable kickback for any load[^3] | ⚠️ No meaningful load = poor hypertrophy stimulus regardless of ROM quality; upgrade to cable version immediately[^3] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '7ba1b002-5f83-46fe-a624-ae2625b2413a'::uuid AND md5(chunk) = '9bbda8850ec222838200bb7b08a8fe9d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Seated Leg Curl (Hip-Flexed)** | Machine | Biceps Femoris LH, Semitendinosus, Semimembranosus | Gastrocnemius (minor) | High | Knee flexion depth + hamstring flexibility; hip-flexed position is the KEY variable - lengthens bi-articular hamstrings at the hip[^11][^4][^5] | Knee at or near full extension (~0deg), hip at ~90deg flexion - hamstrings at full length; pad on distal shin | Knee fully flexed (~130deg+), hamstrings fully contracted | **High (S-Tier - Best Hamstring Exercise)** | ① Seat reclined to full back position (maximize hip flexion for RF + hamstring length); ② Lap pad snug on thighs; ③ Full ROM - knee to full extension at stretch, full flexion at contraction; slow 3-sec eccentric[^11][^13][^5] | ⚠️ Upright seated position (less hip flexion) reduces the lengthened hamstring stimulus - recline the backrest fully; also: not completing full knee extension at start removes the loaded stretch entirely[^4][^5] |
| **Prone Leg Curl (Hip-Extended)** | Machine | Biceps Femoris LH (short + long), Semitendinosus | Gastrocnemius, Sartorius | High | Knee flexion depth; hip-extended position shortens bi-articular hamstrings at hip - less stretch[^11][^21][^4] | Knee at full extension (~0deg), hip in neutral - less hamstring lengthening than seated | Knee at full flexion (~130deg+), heels near glutes | **Medium-High (B-Tier)** | ① Pad on distal shin; ② Full ROM - knee to full extension; ③ Slow eccentric; good second exercise after seated curl for contraction emphasis[^21][^13] | Partial knee flexion at peak - not fully flexing to full ROM; hip elevation off pad at top removes hamstring isolation ⚠️[^21] |
| **Machine Hip Thrust (Glute Drive / Nautilus)** | Machine | Gluteus Maximus | Glute Med/Min, Hamstrings (minimal) | Medium | Hip extension ROM - machine allows easier heavy overload than barbell version[^2][^3][^17] | Hips at ~90deg flexion, shoulders against pad | Full hip extension - 1-2 sec squeeze | **High (S-Tier per Nippard)** | ① Machine provides better load management than barbell version; ② Full hip extension + posterior pelvic tilt at top; ③ 1-2 sec glute squeeze[^2][^3][^17] | Not posteriorly tilting pelvis at top - glute contracts most when pelvis is tucked under, not when the hips are merely elevated ⚠️[^2] |
| **Machine Hip Abduction** | Machine | Gluteus Medius, Gluteus Minimus | TFL, Glute Max (upper) | Medium | Hip adduction at stretch position - machine travel determines ROM[^2][^3][^17] | Pads together (full hip adduction) - glute med at maximum stretch | Pads spread to maximum - glute med fully contracted | **High (S-Tier - Best Upper Glute Exercise per Nippard)** | ① Full adduction at start (pads touching) for loaded stretch; ② Slow eccentric back to pads-together position; ③ Upright torso isolates glute med[^2][^3][^17] | Starting from a partially abducted position - removes the loaded stretch entirely and trains only through the contracted portion of the ROM ⚠️[^3] |
| **45deg Back Extension (Glute/Hamstring Bias)** | Machine | Gluteus Maximus, Biceps Femoris LH | Spinal Erectors, Semimembranosus | High | Hip flexion depth - pad height determines which muscles are emphasized[^22][^23][^24][^25] | Torso perpendicular to floor (full hip flexion); pad at upper ...',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = '9feeb0bf-3bc8-49e6-a48e-5599a07af7f1'::uuid AND md5(chunk) = 'b7ff2bd032940ebbe63fedbb7921ed99';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: SFR Quick Reference - Quads Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Quad Exercise** | Hack Squat Machine | High | Deep knee flexion, forward tibia, easy overload, spine-free[^5][^7][^24] |
| **S** | Pendulum Squat | High | Superior arc mechanics, deep knee flexion, constant tension[^5][^7] |
| **S** | Seated Leg Extension (Reclined, 40deg Hip) | High | Only exercise targeting rectus femoris at full bi-articular length[^1][^2][^23] |
| **A - Excellent** | Dumbbell Bulgarian Split Squat | High | Unilateral deep knee flexion + rear-leg RF stretch[^18][^19][^17] |
| **A** | Belt Squat | High | Full quad ROM with zero spinal load[^5][^7] |
| **A** | Goblet Squat | High | DB counterbalance enables deeper squat for many lifters[^8][^10] |
| **A** | Front Squat | High | Most upright squat = max quad recruitment with depth[^8][^10] |
| **A** | Leg Press (Low Foot, Full Depth) | High | Heavy overload + deep knee flexion[^15][^27] |
| **A** | Smith Machine Squat (Foot Forward) | High | Foot forward = unique knee-over-toe ROM advantage[^8][^10] |
| **A** | Reverse Nordic Curl | High | Best bodyweight rectus femoris + bi-articular stretch[^28][^29][^30] |
| **A** | Sissy Squat (Loaded) | High | Maximum rectus femoris bi-articular stretch[^20][^21] |
| **A** | Single-Leg Cable Squat | High | Unilateral quad depth with balance assist[^10] |
| **A** | Single-Leg Leg Press | High | Unilateral quad tracking and depth[^15][^10] |
| **B - Good** | High Bar Back Squat | High | Foundational compound; ankle ROM often limits depth[^8][^10] |
| **B** | Cable Leg Extension | High | Constant tension upgrade vs. machine[^4][^10] |
| **B** | Zercher Squat | Medium-High | Upright torso forces quad ROM[^8] |
| **B** | Dumbbell Sissy Squat | High | Loaded RF stretch - technique demanding[^20][^21] |
| **C - Moderate** | Low Bar Back Squat | Medium | Hip-dominant; poor standalone quad builder[^5][^7] |
| **C** | Dumbbell Lunge | Medium-High | Good quad ROM if executed correctly[^16] |
| **C** | Barbell Lunge | Medium-High | Same; higher spinal load than dumbbell[^16][^17] |
| **C** | Dumbbell Step-Up | Medium | Box height dependent; moderate quad ROM[^16] |
| **D - Lower Priority** | Jump Squat | Low | Power tool, not hypertrophy tool[^10] |
| **D** | Wall Sit | Low | Mid-range isometric only; no loaded stretch benefit[^10] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'afea8be2-834b-4b37-8b7c-9383042dc3fd'::uuid AND md5(chunk) = 'bb10feea3f34882359eed6e95c09163e';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Quads Exercise Library
### Stretch-Mediated Hypertrophy Edition | Rectus Femoris, Vastus Lateralis, Vastus Medialis, Vastus Intermedius

> **Science Basis:** This library applies long-muscle-length (LML) hypertrophy principles per Milo Wolf, Mike Israetel (RP Strength), and Jeff Nippard. The quadriceps contain two functionally distinct muscles: the **vasti** (VL, VM, VI - single-joint, cross only the knee) and the **rectus femoris** (bi-articular - crosses both hip and knee). This distinction is critical for programming: squats and leg presses stimulate the vasti effectively, but **rectus femoris growth requires dedicated single-joint knee extension with the hip in a more extended position**. 2024 research confirms a reclined (40deg hip flexion) leg extension position produces ~15.8% rectus femoris hypertrophy vs. ~10.9% upright - directly via the lengthened muscle principle. SFR ratings calibrated per Israetel''s framework and Nippard''s 2024 quad tier list. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'b29bb592-2bd7-4353-a8cf-5b927a72a769'::uuid AND md5(chunk) = '417754ea4a62f739f698e9130b6c183a';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Hack Squat Machine** | Machine | Vasti, Rectus Femoris | Glutes, Adductors | High | Ankle dorsiflexion (heel plate elevation helps); machine tracks forward tibia naturally[^24][^25][^26] | Deep knee flexion (~130-145deg+), hips below knees at full depth; feet low on platform | Hips fully extended, knees near lock-out, back on pad | **High (S-Tier - Best Quad Exercise)** | ① Feet LOW on platform (increases knee flexion range); ② Heels elevated via plate/wedge if ankle mobility is lower; ③ Descend until hamstrings contact calves[^5][^7][^25] | ⚠️ Stopping at 90deg knee flexion - removes 40-50deg of the most lengthened quad range; also: feet too high shifts emphasis to glutes and hamstrings[^24][^25] |
| **Leg Press (45deg Sled)** | Machine | Vasti (all), Rectus Femoris | Glutes, Adductors | High | Ankle dorsiflexion + knee flexion; platform angle limits full depth vs. hack squat[^15][^27] | Knees fully bent (~130deg+), sled at bottom, feet shoulder-width, feet LOW on platform | Full sled extension - stop 5deg short of knee lockout | **High (A-Tier)** | ① Feet low and shoulder-width; ② Full depth - knees to chest; ③ Tilt pad fully back (recline) for upright torso and deep knee flexion[^15][^27] | ⚠️ Partial ROM - stopping sled short of full knee flexion; also: feet too high shifts load from quad to glute; heels floating off platform[^15] |
| **Seated Leg Extension (Reclined)** | Machine | Rectus Femoris (primary bias), Vastus Lateralis, Vastus Medialis | None (isolated) | High | Knee flexion depth + **hip flexion angle** - the single most science-supported ROM variable for RF hypertrophy[^1][^2][^3][^23] | Knee fully flexed (start position at ~130deg+), back reclined to ~40deg hip flexion (not 90deg upright) | Knee at full extension - quad fully contracted; but do NOT lock out if targeting lengthened-position growth[^23] | **High (S-Tier)** | ① Recline backrest to ~40deg hip flexion (lean back) - 15.8% more RF growth vs. upright[^2]; ② Place foam pad behind shin pad to maximize start-position knee flexion; ③ Pad on lowest shin, slow eccentric to full knee flexion[^23] | ⚠️ Upright seated position (90deg hip flexion) shortens the rectus femoris at the hip - reduces RF hypertrophy by ~30% compared to reclined; also: machine limiting to only 90deg knee flexion halves the loaded stretch range[^1][^2][^23] |
| **Pendulum Squat** | Machine | Vasti, Rectus Femoris | Glutes, Adductors | High | Ankle dorsiflexion (less demanding than hack squat due to shoulder pad mechanics); knee flexion depth[^5][^7][^10] | Deep knee flexion in pendulum arc (~130-145deg), shoulder pads loaded, feet on plate | Full standing extension via pendulum arc | **High (S-Tier)** | ① Let the machine''s pendulum arc guide movement - don''t fight it; ② Feet low and forward; ③ Full depth - same protocol as hack squat[^5][^7] | Stopping short of full depth - same error as hack squat; unique to pendulum: fighting the arc path creates inefficient leverage ⚠️[^5] |
| **Belt Squat (Cable or Machine)** | Machine | Vasti, Rectus Femoris | Glutes, Core | High | Ankle dorsiflexion + knee flexion; belt minimizes spinal load - ideal for high frequency quad work[^5][^7][^10] | Hip below parallel, deep knee flexion (~130deg+), torso uprig...',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'b3fd7e77-4614-4fb8-b1b8-7e3c534078c6'::uuid AND md5(chunk) = 'f4d069086487b2355dfa0f57d1b01e09';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Shoulders Exercise Library
### Stretch-Mediated Hypertrophy Edition | Anterior Deltoid, Lateral Deltoid, Posterior Deltoid

> **Science Basis:** This library applies long-muscle-length (LML) hypertrophy principles per Milo Wolf, Mike Israetel (RP Strength), and Jeff Nippard. The deltoid''s three heads have distinct fiber origins, moment arms, and ROM requirements - meaning training all three heads requires completely different loading angles and stretch positions. For lateral delts specifically, the most undertrained position is the *arm-at-side (adducted) stretched position*, which is largely ignored by traditional overhead pressing and only emphasized by arm-behind-body cable lateral raise variations. SFR ratings calibrated per Israetel''s framework and Nippard''s 2024 shoulder tier list. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = '2b7cd102-cbc3-4ca9-bcce-ec7836a8cf74'::uuid AND md5(chunk) = 'c2b1d3036eaabeb7655a3103db80f43b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Exercise Library - Machine Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Machine Shoulder Press (Converging/Plate-Loaded)** | Machine | Anterior Deltoid, Lateral Deltoid | Triceps, Upper Trap | High | Shoulder external rotation at bottom - machine cam limits eccentric depth[^2][^37][^4] | Handles at shoulder level, elbows ~90deg of shoulder abduction; machine groove | Arms fully extended overhead - full lockout | **High (A-Tier)** | ① Adjust seat so handles align with shoulder level, not above; ② Full eccentric - handles to shoulder height; ③ Full lockout at top[^2][^4] | Seat set too high places handles above shoulders at start - removes bottom-end shoulder stretch and loads rotator cuff instead ⚠️[^2] |
| **Reverse Pec Deck (Machine Rear Delt Fly)** | Machine | Posterior Deltoid | Rhomboid, Mid Trap, Teres Minor | High | Shoulder horizontal abduction - machine locks arms at 90deg abduction, restricting optimal rear delt angle[^13][^4] | Arms together in front (~0deg horizontal abduction); machine provides loaded stretch at full arm forward position | Arms spread wide to machine limits (~90deg horizontal abduction) - full scapular retraction | **High (S-Tier)** | ① Seat height: handles at shoulder level; ② Full arm extension toward center at stretch; ③ Lead elbows out and back - 45deg arm angle better than 90deg[^2][^4][^13] | ⚠️ Machine locks into 90deg abduction - rear delt peak hypertrophy occurs in 45-60deg abduction zone per pre-script research; note this structural limitation[^13] |
| **Smith Machine Overhead Press** | Machine | Anterior Deltoid, Lateral Deltoid | Triceps, Upper Trap | High | Same as barbell: shoulder external rotation at bottom; fixed bar path[^7][^11] | Bar at upper chest, elbows slightly forward, fixed Smith path | Arms fully extended, bar overhead | **High (B-Tier vs. free weight)** | ① Position bench and feet to allow natural shoulder tracking despite fixed bar path; ② Full range to chest; ③ Use when stabilizer fatigue limits free bar work[^7][^11] | Fixed Smith bar path doesn''t match individual shoulder biomechanics - forces compensatory ROM patterns that can truncate the natural bottom-end stretch ⚠️[^11] |
| **Lateral Raise Machine** | Machine | Lateral Deltoid | Upper Trap, Anterior Delt | Medium | Shoulder adduction - machine provides constant tension but fixed arm position may not match shoulder mechanics[^27][^6] | Arms at sides in pad start position - machine provides tension at or near arm-at-side | Arms raised to ~90deg shoulder abduction - peak lateral contraction | **High (A-Tier)** | ① Adjust seat so elbow pad aligns with shoulder pivot point (crucial); ② Full arm drop at bottom to loaded stretch; ③ Control eccentric[^27][^6] | ⚠️ Seat misalignment - elbow pads above or below the shoulder pivot create a lever mismatch that reduces effective ROM by 30-40% and causes compensatory trap recruitment[^27] |
| **Pec Deck Rear Delt (Reverse Grip)** | Machine | Posterior Deltoid | Rhomboid, Mid Trap | High | Shoulder horizontal abduction; same structural limitation as standard reverse pec deck re: arm angle[^13][^4] | Arms together, reverse grip on pec deck handles - shoulder in full forward horizontal position | Arms spread wide, elbows at ~45deg angle at peak | **High (A-Tier)** | ① Sit facing pad; ② Use handles or elbow pa...',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = '3778a575-94dc-4d25-93fa-5dd648752695'::uuid AND md5(chunk) = '6109324e1d92b47b64e0326715d06152';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Exercise Library - Dumbbell Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Dumbbell Skull Crusher (Flat Bench)** | Dumbbell | Triceps Long Head, Lateral Head | Medial Head | High | Elbow flexion + shoulder position; DBs can travel slightly behind head (more long head stretch than bar)[^13][^16] | Elbows fully flexed, DBs beside/behind head - similar long head stretch to EZ bar but slightly more ROM due to DB freedom | Elbows fully extended, DBs above chest | **High (A-Tier)** | ① DBs travel alongside head (not to forehead) - more ROM than bar[^13]; ② Elbows point toward ceiling; ③ Slow eccentric to stretch[^13][^16] | DBs going to forehead instead of alongside/behind head - same error as EZ bar variant; caps the long head stretch ⚠️[^13] |
| **Dumbbell Overhead Triceps Extension (Two-Hand)** | Dumbbell | Triceps Long Head (primary) | Lateral Head, Medial Head | High | Shoulder flexion - same overhead requirement as barbell version; single DB held overhead[^1][^5][^6] | Elbows fully flexed, DB behind head, arms vertical - long head fully stretched | Arms fully extended overhead, DB above head | **High (A-Tier)** | ① Hold DB with both hands around one end; ② Elbows stay close to head (not flaring); ③ Full elbow flexion at bottom[^1][^5] | ⚠️ Same elbow flare error as barbell version; also: less depth at bottom because DB hits back of head - use a lighter DB or sit at edge of bench to allow deeper descent[^5] |
| **Single-Arm Dumbbell Overhead Extension** | Dumbbell | Triceps Long Head (isolated, unilateral) | Lateral Head, Medial Head | High | Shoulder flexion + side lean; single arm version often allows deeper ROM than bilateral[^2][^5] | Elbow fully flexed, DB behind head, arm truly vertical | Arm fully extended overhead | **High (A-Tier)** | ① Support elbow with opposite hand for stability; ② True overhead arm position - not angled; ③ Full elbow flexion at bottom - let the stretch happen[^2][^5] | Arm angling forward (shoulder partially flexed, not fully elevated) - reduces long head lengthening ⚠️[^5] |
| **Lying Dumbbell Triceps Extension (Pullover-Ext)** | Dumbbell | Triceps Long Head | Lats, Lateral Head | High | Shoulder flexion + elbow flexion; can extend arm into full overhead position on flat bench while lying[^2][^17] | Elbow fully flexed, arm extended back above/behind head while lying - long head maximally lengthened at both shoulder and elbow | Arm extended at ceiling, elbow locked out | **High (A-Tier per Nippard)** | ① Flat bench; arm starts from straight overhead (past vertical - long head bias); ② Let arm travel behind head during eccentric; ③ Neutral grip (palms facing each other) gives a different elbow and forearm position[^2][^17] | ⚠️ Starting position too far forward (arm not going past vertical behind head) - misses the extreme long head stretch that makes this variation uniquely valuable[^17] |
| **Dumbbell Kickback** | Dumbbell | Triceps Lateral Head (peak contraction), Medial Head | Long Head (minimal) | Medium | Elbow extension at peak; shoulder in ~90deg extension behind body - loads ONLY at lockout since gravity is perpendicular at bottom[^2][^3][^8] | Elbow at full flexion, arm at side - minimal tension here (gravity works vertically, arm horizontal) | Arm fully extended behind body - peak tension | **Low (F-Tier per Nippard - Worst Exercise)** |...',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '3050b477-befd-4896-9a3d-272dc84343f8'::uuid AND md5(chunk) = 'daf9b754cd260e32edc8c91683ac5583';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: SFR Quick Reference - Triceps Ranked by Hypertrophy Priority',
      chunk = '| Priority Tier | Exercise | SFR | Key Strength |
|---|---|---|---|
| **S - Best Triceps Exercise** | Overhead Cable Extension (Rope/Bar, Face-Away) | High | 40% more hypertrophy vs. pushdowns; long head maximally loaded in overhead position[^1][^4][^6] |
| **S** | Single-Arm Overhead Cable Extension | High | Unilateral S-tier per Nippard - superior long head ROM and isolation[^2][^19] |
| **A - Excellent** | EZ Bar Skull Crusher (Decline) | High | Long head bias; decline enhances stretch vs. flat bench[^13][^5] |
| **A** | EZ Bar Skull Crusher (Flat, Behind Head) | High | Full long head stretch when bar goes behind head[^13] |
| **A** | Close-Grip Bench Press | High | Best compound triceps overloading movement[^14][^15] |
| **A** | JM Press | High | Heavy compound with intermediate elbow path[^3][^11] |
| **A** | Parallel Bar Dips (Upright) | High | Bodyweight compound; full ROM across all three heads[^3][^22] |
| **A** | Lying DB Triceps Extension (Pullover-Ext) | High | Extreme long head stretch from behind-head arm position[^2][^17] |
| **A** | Single-Arm DB Overhead Extension | High | Full ROM + unilateral long head isolation[^2][^5] |
| **A** | Cable Bar Pushdown | High | Stable heavy lateral/medial head work + full lockout[^2][^3][^8] |
| **A** | Cable Rope Pushdown | High | Lateral head peak contraction with rope spread[^2][^3] |
| **A** | Reverse Grip Cable Pushdown | High | Best medial head isolation[^3][^12][^21] |
| **A** | Katana Cable Extension | High | Unique long head arc loading[^2][^3] |
| **A** | Cable Kickback (Low Pulley) | High | Constant tension lateral head kickback - vastly superior to DB[^2][^3] |
| **A** | Machine Tricep Extension (Overhead Position) | High | Overhead machine = overhead cable benefits[^2][^5] |
| **A** | Dumbbell Skull Crusher | High | More ROM than EZ bar at bottom - DBs pass alongside head[^13][^16] |
| **B - Good** | Barbell Overhead Triceps Extension | Medium-High | Good long head; wrist position can limit loading[^1][^5] |
| **B** | Tate Press | Medium-High | Medial head variety; less room for overload[^3][^12] |
| **B** | Machine Dip | Medium-High | Guided dip with overload potential[^3][^22] |
| **B** | Machine Tricep Pushdown (Cam) | High | Cam provides good resistance curve[^2][^3] |
| **B** | Diamond Push-Up | Medium | Decent bodyweight option; lower load ceiling[^20][^16] |
| **C - Moderate** | Bench Dip | Low-Medium | Poor shoulder mechanics; less useful ROM[^3][^22] |
| **C** | Pike Push-Up | Medium | Good overhead bodyweight substitute[^5][^20] |
| **F - Avoid** | Dumbbell Kickback | Low | Zero tension in stretched position - direct ROM-based hypertrophy failure[^2][^3][^8] |

***',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '3903eeaf-b6c5-4c02-885f-e305795c8286'::uuid AND md5(chunk) = 'fe05b1ad43570d106adf633a69362627';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Exercise Library - Cable Exercises',
      chunk = '| Exercise Name | Equipment | Primary Muscle | Secondary Muscle | ROM Demand | Key ROM Limitation | Stretch Position | Peak Contraction | Hypertrophy Rating (SFR) | Technique Cues (3 max) | Common ROM Error |
|---|---|---|---|---|---|---|---|---|---|---|
| **Overhead Cable Triceps Extension (Rope, Face-Away)** | Cable | Triceps Long Head (primary), All Heads | None | High | Shoulder flexion - arm must be truly overhead; elbow must fully flex at stretch; this is the #1 most science-supported triceps exercise[^1][^18][^4][^6] | Elbows fully flexed, hands behind head, shoulder in full flexion (~180deg) - long head maximally stretched at both joints | Arms fully extended forward/overhead, elbows locked | **High (S-Tier - Best Triceps Exercise per Science and Nippard)** | ① Stand tall facing away from low/mid pulley; ② Elbows stay fixed beside head - no flare; ③ Full elbow flexion at stretch - let hands descend behind head as deep as possible[^1][^18][^4][^8] | ⚠️ Elbows flaring outward removes the overhead position and long head stretch - the single most important ROM cue for this exercise; also: cable pulley too high reduces the stretch position at the bottom[^18][^10] |
| **Single-Arm Overhead Cable Extension** | Cable | Triceps Long Head (unilateral) | Lateral Head, Medial Head | High | Same shoulder flexion + elbow flexion as bilateral version; unilateral allows deeper individual ROM[^2][^3][^19] | Single elbow fully flexed, arm overhead from low cable | Single arm fully extended overhead | **High (S-Tier per Nippard)** | ① Single arm provides greater ROM freedom vs. bilateral; ② Support free hand against knee or thigh; ③ Full stretch at bottom - elbow past 90deg[^2][^3][^19] | ⚠️ Same elbow flare and insufficient elbow flexion at stretch as bilateral version[^19] |
| **Cable Rope Pushdown (Neutral Shoulder)** | Cable | Triceps Lateral Head (primary), Medial Head | Long Head (reduced - shortened shoulder position) | High | Elbow extension to full lockout; shoulder neutral (arm at side) reduces long head involvement[^2][^3][^20] | Elbows at ~90deg or less, hands near chest/chin - less long head lengthening | Elbows fully extended at sides, rope ends spread | **Medium-High (A-Tier)** | ① Spread rope ends at lockout - maximize lateral head contraction; ② Full lockout on every rep; ③ Elbows stay fixed at sides (no elbow drift forward)[^2][^3][^20] | ⚠️ Elbows drifting forward as weight increases - this shortens the triceps in the lengthened position and removes lateral head isolation; also: not fully locking out reduces peak lateral/medial head contraction[^2] |
| **Cable Bar Pushdown (Pronated Grip)** | Cable | Triceps Lateral Head, Medial Head | Long Head (minor) | High | Elbow extension; straight bar maximizes wrist pronation - better stability than rope for some lifters[^2][^3][^8] | Elbows at ~90deg, bar near chin - neutral shoulder position | Elbows fully extended | **High (A-Tier per Nippard)** | ① Bar provides more stability for heavier loads vs. rope; ② Full lockout; ③ Elbows fixed at sides[^2][^3][^8] | Partial lockout (stopping at 20-30deg short of full extension) - removes peak lateral head contraction ⚠️[^2] |
| **Reverse Grip Cable Pushdown (Supinated)** | Cable | Triceps Medial Head (primary) | Lateral Head, Long Head | High | Elbow extension; supinated grip shifts recruitment to medial head at lockout[^3][^12][^21] | Elbows at ~90deg, hands near chin, supinated grip | Elbows fully extended, supinated - medial head fully c...',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '49b0e33e-6caa-4cb3-a65f-436a56143702'::uuid AND md5(chunk) = 'dfb5912ec187383e35851e78b881b5c6';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Overview',
      chunk = '# ROMRx +Bodybuilding - Triceps Exercise Library
### Stretch-Mediated Hypertrophy Edition | Triceps Long Head, Lateral Head, Medial Head

> **The Single Most Supported Finding in Hypertrophy Research for This Muscle Group:** A landmark 2022 study published in the *European Journal of Sport Science* found that overhead triceps extensions produced **~40% more total triceps hypertrophy** than cable pushdowns - even when the overhead group used *less absolute load*. This directly demonstrates stretch-mediated hypertrophy in the triceps long head. The mechanism: the triceps long head is **bi-articular** (crosses both shoulder and elbow); shoulder flexion (arm overhead) stretches the long head at the shoulder joint, placing it in a fully lengthened position before the elbow even begins extending. The lateral and medial heads are single-joint and respond to elbow extension regardless of shoulder position. The central programming implication: prioritize overhead-position exercises for long head development, and add side-or-behind-body exercises as secondary for lateral/medial head isolation. SFR ratings per Nippard''s 2024 triceps tier list. Exercises where less ROM **directly reduces hypertrophic stimulus** are flagged with ⚠️.[^1][^2][^3][^4][^5][^6][^7][^8]

***',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '8032505b-35f6-4398-b665-ebc91b9f545b'::uuid AND md5(chunk) = '9403ba0a26d2379c140f749d1703aac6';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Key Science Notes',
      chunk = '**The Definitive Finding - Overhead vs. Neutral Position:**[^4][^6][^1]

The 2022 Maeo et al. study in the *European Journal of Sport Science* performed a within-subject design (one arm does overhead extensions, the other does pushdowns) for 12 weeks. MRI showed the overhead arm gained **~40% more triceps volume** (20% vs. 14%). This happened even though the overhead group used *lighter absolute loads*. The mechanism is purely the lengthened long head position: the bi-articular long head (~55-60% of triceps mass) is stretched at both the shoulder (fully elevated) AND the elbow (fully flexed) simultaneously.[^6][^23][^1][^4]

**⚠️ Exercises where less ROM DIRECTLY reduces hypertrophic stimulus:**

- ⚠️ **Dumbbell Kickback:** Zero tension in the lengthened position (elbow flexed, arm at side) because gravity acts vertically and the arm is horizontal - no resistance at the stretch. The entire stimulus occurs only at the contracted (arm fully extended) position. Replace with cable kickback at low pulley for constant tension[^2][^3][^8]
- ⚠️ **Any Overhead Extension with Elbow Flare:** Elbows flaring outward during overhead extensions moves the arm out of shoulder flexion - the long head shortens at the shoulder, converting the exercise to a neutral-position extension. This can halve the long head hypertrophic stimulus[^5][^10]
- ⚠️ **Skull Crushers to Forehead (Not Behind Head):** Bar traveling to the forehead keeps the shoulder at 90deg flexion; allowing the bar to travel behind the head increases shoulder flexion past 90deg and significantly increases long head loading. This is the single most common ROM error in skull crusher execution[^13][^5]
- ⚠️ **Cable Kickback with HIGH Pulley:** Recreates the dumbbell kickback''s zero-tension-at-stretch problem; the pulley must be at the LOW position to maintain tension throughout the elbow-flexed starting position[^3][^2]
- ⚠️ **Pushdowns Without Full Lockout:** The lateral and medial heads are mono-articular (cross only the elbow); their peak contraction requires complete elbow extension. Consistently stopping reps 10-20deg short of lockout substantially reduces the peak stimulus for both heads[^20][^2]

**Programming Implication - The 3-Category Framework:**[^2][^3][^5]
1. **Overhead position (long head priority):** Overhead cable extension, skull crusher to behind head, DB overhead extension
2. **Neutral position (lateral + medial head):** Pushdowns (rope/bar), CGBP, machine extension
3. **Behind-body arc (lateral peak contraction):** Cable kickback (low pulley), katana extension

A complete triceps program covers all three categories. Over-indexing on pushdowns alone leaves the long head systematically undertrained - which is the most common triceps programming error in hypertrophy training.[^8][^2]

---',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = 'a48efaa9-4adb-4647-b471-e84c5934b1d2'::uuid AND md5(chunk) = 'e2f68be3718965ee68b3485d3f01489d';

UPDATE public.rombot_knowledge
  SET chunk = '### 1\. Effort Calibration

Keep most work at **0-2 RIR**. On isolation movements, you may occasionally push to **0 RIR** (technical failure) on the last set.

### 2\. Load Progression

Use **double progression**:

- When you hit the top of the prescribed rep range on all sets at target RIR, increase load by the smallest increment  
- Work back through the range with the new load

### 3\. Volume Management

Track **weekly sets per muscle group** and aim for:

- **16-20 sets/week** for non-priority muscles  
- **20-24 sets/week** for one or two priority muscles (only if recovery allows)

**Priority muscle selection:** Choose 1-2 muscle groups to emphasize based on physique goals (e.g., chest \+ back, or glutes \+ side delts). Allocate extra sets on Days 4 and 5 to these areas.

### 4\. Deload Protocol

When performance plateaus or regresses for more than 1-2 weeks, or fatigue accumulates noticeably, implement a **1-week deload**:

- Reduce total sets by approximately **50%**  
- Keep loads similar to usual training  
- Stop all sets at **3 RIR**  
- Resume usual volume the following week

### 5\. Auto-Regulation

Advanced trainees should develop skill in auto-regulating volume:

- If a session feels unusually difficult (poor sleep, high life stress), reduce sets by 20-30% that day  
- If recovery is excellent and performance is trending up, small volume additions (\~1 set/week to priority muscles) may be appropriate

---',
      source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '00541bce-df5f-4a0c-9615-c0d0c291d2d0'::uuid AND md5(chunk) = 'bdea39944cb6383c94ae190fda5c8ff8';

UPDATE public.rombot_knowledge
  SET chunk = '### 1\. Effort Calibration

Keep most sets at **1-2 RIR**. On the last set of isolation exercises, you may occasionally train to **0 RIR** (technical failure).

### 2\. Double Progression

Use a **double progression** model:

- Select a rep range for each exercise (e.g., 8-12)  
- When you can complete all prescribed sets at the **top of the range** while maintaining target RIR, **increase the load** by the smallest increment next session  
- Work back up through the rep range with the new load

### 3\. Volume Progression (Optional)

If recovery is consistently excellent for 2-3 weeks (based on sleep quality, soreness levels, and performance trends), you may add **1 set per week** to one or two priority muscle groups until you reach approximately **14-18 sets per week** for those muscles.

**Example:** Add 1 set to quadriceps on Lower 1 (making exercise \#3 go from 3 to 4 sets) OR add 1 set to back work on Upper 1\.

### 4\. Deload Protocol

If performance stalls or regresses across multiple sessions, or fatigue accumulates noticeably, implement a **deload week**:

- Reduce total sets by approximately 40-50%  
- Keep the same loads  
- Stop all sets at 3-4 RIR  
- Resume usual programming the following week

---',
      source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = '06b7013c-62ad-42c8-8bd7-2cada342ff69'::uuid AND md5(chunk) = '7384d64846e8e0b5e3599e52e364167d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Exercise Library - Bodyweight Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = '1465cc11-b543-43a5-994c-14a71c388ec6'::uuid AND md5(chunk) = '3b5ab2ff780e26e7701414b48d460cfa';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Biceps Exercise Library: Exercise Library - Machine Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Biceps.md',
      embedding = NULL
  WHERE id = 'd7171203-d318-48ff-93f3-67f10d14de87'::uuid AND md5(chunk) = '5abb78c3ffb4d1dfa1c2c9a4b5e4f98b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Exercise Library - Cable Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '325a71d3-8ffb-43e9-804c-f1a2aed9cd5b'::uuid AND md5(chunk) = 'c77174c1ec8bdaf4a41617e0c818167f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Calves Exercise Library: Exercise Library',
      source_citation = 'ROMRx +Bodybuilding KB - Calves.md',
      embedding = NULL
  WHERE id = '56b0b5f8-d1db-406c-b3a0-08688b29e0d9'::uuid AND md5(chunk) = 'c9e957420c85b7b4643038d1e65b8bb1';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Chest Exercise Library: Exercise Library - Cable Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Chest.md',
      embedding = NULL
  WHERE id = '7479cdcc-63d1-4351-b6ac-f848667bfab2'::uuid AND md5(chunk) = '0fa506d34459430ae09bcc63019d73f0';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Exercise Library - Machine Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '3d89272d-f914-456c-9223-ed2977d2e895'::uuid AND md5(chunk) = '5c642f1301b2b49e3f12f0a75be6c9ac';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Exercise Library',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '70a65842-7b28-4a0f-ae49-8e5658204fda'::uuid AND md5(chunk) = '5fdc149914b12e71b0ec7e66ce01364f';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Core Exercise Library: Exercise Library - Bodyweight Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Core.md',
      embedding = NULL
  WHERE id = '7c637bb1-2ca4-4e0d-a118-e35a5c43af1f'::uuid AND md5(chunk) = 'cd702637d317a88a31d310ab4bcdd24d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: SFR Quick Reference - Forearms Ranked by Hypertrophy Priority',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '23156ad0-54ac-414e-b9c4-bca1057e965d'::uuid AND md5(chunk) = '0c557e230989ced192402d721e4bdb24';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: SFR Quick Reference - Forearms Ranked by Hypertrophy Priority - Wrist Extensors',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '4d1d9725-774d-4cf7-8d66-aca1d5f1fa2c'::uuid AND md5(chunk) = '51f2460399d404fd9530ac43baf24b09';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: SFR Quick Reference - Forearms Ranked by Hypertrophy Priority - Wrist Flexors',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = '672996d2-6667-4bf3-a8a6-1562691bdab0'::uuid AND md5(chunk) = '3ab4d55790087e341650615ae43a6793';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Forearms Exercise Library: Exercise Library - Machine Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Forearms.md',
      embedding = NULL
  WHERE id = 'c2b3011a-f8ee-4794-bf9b-d4f1a5b0d8fc'::uuid AND md5(chunk) = '1f6f1b3833b6a6a9f466f0283d4242bd';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Hamstrings & Glutes Exercise Library: Exercise Library - Dumbbell Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - HamstringsGlutes.md',
      embedding = NULL
  WHERE id = 'd3d896af-6738-4785-ad2b-0443067bbe59'::uuid AND md5(chunk) = '1b75ed19fc03541aca11d0441379da5b';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Quads Exercise Library: Exercise Library - Dumbbell Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Quads.md',
      embedding = NULL
  WHERE id = 'bd9427cd-41af-410a-8537-08320df274c8'::uuid AND md5(chunk) = '5d4d8655f41c3fcdfdee7979b239007d';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Exercise Library - Dumbbell Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = '228c2b29-1362-4944-8172-64d2d58cb2bb'::uuid AND md5(chunk) = '82edf2ca4109ea59b17672267ed8a3a8';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Shoulders Exercise Library: Exercise Library - Cable Exercises',
      source_citation = 'ROMRx +Bodybuilding KB - Shoulders.md',
      embedding = NULL
  WHERE id = 'c7378fe9-4c92-46dc-b560-06713bd15030'::uuid AND md5(chunk) = 'aa7c308b10f3f684403512d7e824b3b9';

UPDATE public.rombot_knowledge
  SET topic = 'ROMRx +Bodybuilding - Triceps Exercise Library: Exercise Library',
      source_citation = 'ROMRx +Bodybuilding KB - Triceps.md',
      embedding = NULL
  WHERE id = '05da443a-c700-4370-9844-ab78b6e7c5e7'::uuid AND md5(chunk) = 'e461e5010474c67969a95950b2167131';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '25261ca0-3983-4c9d-b97c-ac71310d7394'::uuid AND md5(chunk) = '01f80a94c043955c0b5b6f4adb727018';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '2da892a0-9a67-46a8-ae61-2545b2df3d5c'::uuid AND md5(chunk) = '2e53bc19f9e58ed908a2e202cdceec90';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '4d7467f5-59cc-4ae5-8bb9-115ad862fadd'::uuid AND md5(chunk) = '13a2d779aa8aec9880f6647610887547';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'e0a39abb-77fd-4739-ac5e-15ce6f83d8d5'::uuid AND md5(chunk) = '1b77fb9b77314098abdb1f6703ab87c8';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'e1a0946c-5ff8-459d-ab28-b7bdd7fa9992'::uuid AND md5(chunk) = 'f066a5cb11eb2cf4e2d35dc34e5055b0';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '19fe12bc-0a9d-44f7-8269-b951010b8806'::uuid AND md5(chunk) = 'e575efa271c477349aa15d01123a75b2';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = '7b9dc318-f772-409c-9bf6-468a4f415723'::uuid AND md5(chunk) = 'e3d552b476a66f3035f0aa0fc9677a9a';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Advanced_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'ddc0acd0-d7b1-4e2f-a155-0531051b186c'::uuid AND md5(chunk) = '59441a7647c68786093cf20b5a744835';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Beginner_Hypertrophy.md',
      embedding = NULL
  WHERE id = '0b255ac4-03d6-426e-9e12-1cd7dbb90cd2'::uuid AND md5(chunk) = '7a54584801b9713ad09416b005c1eaab';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Beginner_Hypertrophy.md',
      embedding = NULL
  WHERE id = '91d17cd2-9a42-4ffa-b71b-01d89f11572f'::uuid AND md5(chunk) = '64e251853cedbadc3a22e7fd53608fd4';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Beginner_Hypertrophy.md',
      embedding = NULL
  WHERE id = '9b4603a2-df9d-4b66-9f42-213f6456a765'::uuid AND md5(chunk) = 'dd0ee128cbbcbbe672abfa281caeece7';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Beginner_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'a73f6fe1-24a7-4fdb-9ab0-15034bee1ff6'::uuid AND md5(chunk) = '9858cabe477fcdc5b0d0b41d0704814c';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Beginner_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'e5964ab1-6138-4603-a585-a62dd32f8f65'::uuid AND md5(chunk) = '70451978d5ecdae0a3c3aa6237ec10cf';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = '07046ea1-f01f-45a9-ba61-b08a2598fd71'::uuid AND md5(chunk) = '6d6056e80438ae28354576d1f002c255';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = '46473723-2484-4d6b-9b42-2940772d3fcf'::uuid AND md5(chunk) = '728a31b4ec225a958094c3a35cd25e5c';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'bdb611fd-f8e9-46ad-9fa9-4243a497aee8'::uuid AND md5(chunk) = '9cfeaea175150c5c8908200bb690714d';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'f4e05884-5d53-4081-8195-d76b1c197e4b'::uuid AND md5(chunk) = 'f0ca814b2243947cf1a25850dfcc353c';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'f8d6722e-a739-4c1f-8f14-176fe9db4c07'::uuid AND md5(chunk) = 'f868023b6a99e5f59c6e59df4fff730a';

UPDATE public.rombot_knowledge
  SET source_citation = 'ROMRx +Bodybuilding Program - Intermediate_Hypertrophy.md',
      embedding = NULL
  WHERE id = 'f925eb9b-295e-4839-91ae-5ec5cff89230'::uuid AND md5(chunk) = 'ab947720a97517c2ce9f205887bfc4c9';
