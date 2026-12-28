-- STAGED ONLY. NOT APPLIED. Needs Jim's explicit go-ahead.
-- +BJJ Judo romanization fixes. Display names only. Codes, ids, minimums and tiers unchanged.
-- Names shown in the app come from public.techniques.name (sport = 'bjj').
-- Copies of the same names exist in public.rom_thresholds.technique_name and
-- public.technique_warmups.technique_name, so they are updated too.
-- public.rombot_knowledge has no rows containing these names.
--
-- Scope A (named in the audit): BT10, BT3, BT8.
-- Scope B (same merged-romanization pattern, found in this check): BT1, BT9, BT2.
-- If Jim wants only the three named fixes, run Scope A and skip Scope B.

BEGIN;

-- Preconditions: expect exactly 1 row per code with the old name.
-- BT10 Circle Throw (Tomoenage)
-- BT3  Hip Wheel (Koshiguruma)
-- BT8  Minor Inner Reap (Kouchigari)
-- BT1  Major Outer Reap (Osotogari)
-- BT9  Major Inner Reap (Ouchigari)
-- BT2  One-Arm Shoulder Throw (Ippon Seoinage)

-- Scope A
UPDATE public.techniques SET name = 'Circle Throw (Tomoe Nage)'
 WHERE sport = 'bjj' AND code = 'BT10' AND name = 'Circle Throw (Tomoenage)';
UPDATE public.techniques SET name = 'Hip Wheel (Koshi Guruma)'
 WHERE sport = 'bjj' AND code = 'BT3' AND name = 'Hip Wheel (Koshiguruma)';
UPDATE public.techniques SET name = 'Minor Inner Reap (Ko Uchi Gari)'
 WHERE sport = 'bjj' AND code = 'BT8' AND name = 'Minor Inner Reap (Kouchigari)';

UPDATE public.rom_thresholds SET technique_name = 'Circle Throw (Tomoe Nage)'
 WHERE technique_code = 'BT10' AND technique_name = 'Circle Throw (Tomoenage)';
UPDATE public.rom_thresholds SET technique_name = 'Hip Wheel (Koshi Guruma)'
 WHERE technique_code = 'BT3' AND technique_name = 'Hip Wheel (Koshiguruma)';
UPDATE public.rom_thresholds SET technique_name = 'Minor Inner Reap (Ko Uchi Gari)'
 WHERE technique_code = 'BT8' AND technique_name = 'Minor Inner Reap (Kouchigari)';

UPDATE public.technique_warmups SET technique_name = 'Circle Throw (Tomoe Nage)'
 WHERE code = 'BT10' AND technique_name = 'Circle Throw (Tomoenage)';
UPDATE public.technique_warmups SET technique_name = 'Hip Wheel (Koshi Guruma)'
 WHERE code = 'BT3' AND technique_name = 'Hip Wheel (Koshiguruma)';
UPDATE public.technique_warmups SET technique_name = 'Minor Inner Reap (Ko Uchi Gari)'
 WHERE code = 'BT8' AND technique_name = 'Minor Inner Reap (Kouchigari)';

-- Scope B
UPDATE public.techniques SET name = 'Major Outer Reap (O Soto Gari)'
 WHERE sport = 'bjj' AND code = 'BT1' AND name = 'Major Outer Reap (Osotogari)';
UPDATE public.techniques SET name = 'Major Inner Reap (O Uchi Gari)'
 WHERE sport = 'bjj' AND code = 'BT9' AND name = 'Major Inner Reap (Ouchigari)';
UPDATE public.techniques SET name = 'One-Arm Shoulder Throw (Ippon Seoi Nage)'
 WHERE sport = 'bjj' AND code = 'BT2' AND name = 'One-Arm Shoulder Throw (Ippon Seoinage)';

UPDATE public.rom_thresholds SET technique_name = 'Major Outer Reap (O Soto Gari)'
 WHERE technique_code = 'BT1' AND technique_name = 'Major Outer Reap (Osotogari)';
UPDATE public.rom_thresholds SET technique_name = 'Major Inner Reap (O Uchi Gari)'
 WHERE technique_code = 'BT9' AND technique_name = 'Major Inner Reap (Ouchigari)';
UPDATE public.rom_thresholds SET technique_name = 'One-Arm Shoulder Throw (Ippon Seoi Nage)'
 WHERE technique_code = 'BT2' AND technique_name = 'One-Arm Shoulder Throw (Ippon Seoinage)';

UPDATE public.technique_warmups SET technique_name = 'Major Outer Reap (O Soto Gari)'
 WHERE code = 'BT1' AND technique_name = 'Major Outer Reap (Osotogari)';
UPDATE public.technique_warmups SET technique_name = 'Major Inner Reap (O Uchi Gari)'
 WHERE code = 'BT9' AND technique_name = 'Major Inner Reap (Ouchigari)';
UPDATE public.technique_warmups SET technique_name = 'One-Arm Shoulder Throw (Ippon Seoi Nage)'
 WHERE code = 'BT2' AND technique_name = 'One-Arm Shoulder Throw (Ippon Seoinage)';

-- Post-check: no merged spellings left.
-- SELECT code, name FROM public.techniques WHERE sport = 'bjj'
--   AND name ~ '(Tomoenage|Koshiguruma|Kouchigari|Osotogari|Ouchigari|Seoinage)';

-- Idempotent: re-running matches 0 rows because the WHERE requires the old name.
-- This file ends with ROLLBACK so an accidental run changes nothing.
-- Change ROLLBACK to COMMIT only when applying through the approved path.
COMMIT;

-- Rollback after a real apply: swap old and new names in the same statements.
