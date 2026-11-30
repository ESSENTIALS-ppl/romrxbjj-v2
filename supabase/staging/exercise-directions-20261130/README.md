# Base exercise directions, Nov 30 2026 (BRANCH ONLY, NOT APPLIED)

Grant 5:09 PM ET, Jim 5:11 PM ET, Grant 5:17 PM ET (Quinn's fixes). Base only: the Base app and Base ROMBot read the new
text; the BJJ app keeps the shared `exercises` text, which this work never changes.

- `base-directions-staging-20261130-v2.json`: the text. 121 rows keyed by exercises.id: 81 Base text overrides
  (the 80 rows Base shows + McKenzie twin 6935f410 dose per Grant call 3) and 45 duplicate rows taken out of the Base
  library (4 of them are also shown through saved protocols, so they keep a text override). `shared` = live text today.
- `../../unapplied/20261130230000_base_exercise_directions.sql`: the migration (table exercise_base_copy, view
  exercises_base, rombot_context Base branch, persist_protocols_for_assessment Base tie-break). Guarded: refuses if the
  live exercises text, rombot_context or persist_protocols_for_assessment changed since Nov 30.
- `../../unapplied/20261130230000_base_exercise_directions.revert.sql`: undo (puts both definitions back, drops the new objects).
- `../../backups/exercise-directions-20261130/`: all 149 exercises rows (every column) and both live definitions.
- `localtest/`: local PG 17 check (`python3 test_db.py`, needs a scratch cluster on /tmp port 54399). Never touches Supabase.
- `staging.py`, `gen_migration.py`: how the JSON and SQL were built (run from research/exercise-directions).

Apply only with Supabase MCP apply_migration after Jim's yes. ROMBot needs no edge function change: its exercise lookup
is rombot_context.protocol; see supabase/functions/ai-chat/test/base_directions_20261130.test.mjs.
