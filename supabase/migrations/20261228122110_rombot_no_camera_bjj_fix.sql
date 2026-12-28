-- Jim permanent hard rule (2026-12-28, 7:15 AM ET): ROMRx and the ROMeter NEVER use a camera.
-- The ROMeter measures range of motion using the phone's built-in motion/tilt sensors.
-- Fix the one rombot_knowledge row (sport bjj) that said "shown on camera".
UPDATE public.rombot_knowledge
SET chunk = replace(
      chunk,
      'ROMRx +BJJ uses the active range shown on camera, meaning the range you reach by moving yourself.',
      'ROMRx +BJJ uses the active range measured by your phone''s motion sensors, meaning the range you reach by moving yourself.'
    ),
    embedding = NULL
WHERE id = 'f70defa7-c9da-497b-9d49-2ec5a7b0bbec'
  AND sport = 'bjj'
  AND position('ROMRx +BJJ uses the active range shown on camera, meaning the range you reach by moving yourself.' in chunk) > 0;
