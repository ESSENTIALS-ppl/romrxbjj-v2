# ai-chat, Base dose rule (staged, NOT deployed)

Grant 5:37 PM ET Mon Nov 30 2026, BASE ONLY. Base ROMBot states each move's dose from the Base text
(exercise_base_copy / exercises_base via rombot_context) and says "3 sets of 10" only when a move has no dose.
The sport (BJJ) prompt is byte-identical (proof: supabase/functions/ai-chat/test/base_dose_20261130.test.mjs).

- source/ = live ai-chat code (v108 readback, handler.js sha256 21af75b8; live label v109) with ONE change in handler.js:
  formatProtocol(protocol, base) + baseDose(); the Base prompt calls formatProtocol(m, true) and its "Dose rule:" line is
  replaced. CSport and everything else unchanged. Other files copied byte for byte from the v108 staged source.
- Order on Jim's yes: apply supabase/unapplied/20261130230000_base_exercise_directions.sql via MCP apply_migration FIRST,
  then deploy this function. Deployed before the migration, Base ROMBot would quote the OLD shared doses word for word.
- Rollback: redeploy the v108 source (supabase/staged/ai-chat-v108-20261124 on fix/ai-chat-live-v105-v106-sync-20261124).
- Do not deploy from supabase/functions/ai-chat on this branch: that folder is main's older copy, not live.
