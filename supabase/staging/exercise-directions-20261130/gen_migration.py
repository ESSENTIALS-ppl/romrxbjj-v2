# Generates the UNAPPLIED Base-directions migration, its revert, and the backups from the staging JSON.
import json, hashlib, sys, os
ID = '20261130230000_base_exercise_directions'
OUT = sys.argv[1]  # server repo root
st = json.load(open('staging/base-directions-staging-20261130-v5.json'))
viewdef = open('staging/rombot_context-live-viewdef-20261130.sql').read()
VIEW_MD5 = hashlib.md5(viewdef.encode()).hexdigest()
fndef = open('staging/persist_protocols_for_assessment-live-20261130.sql').read()
FN_MD5 = hashlib.md5(fndef.encode()).hexdigest()
OLD_FN_DECL = "  v_ranked text[];\nBEGIN\n"
NEW_FN_DECL = "  v_ranked text[];\n  v_is_base boolean;\nBEGIN\n"
OLD_FN_FOUND = "  IF NOT FOUND THEN\n    RETURN jsonb_build_object('ok', false, 'error', 'assessment_not_found');\n  END IF;\n"
NEW_FN_FOUND = OLD_FN_FOUND + "  -- Nov 30 2026 Base directions: Base assessments never pick a row retired from the Base library (exercise_base_copy).\n  -- Sport assessments (BJJ) keep exactly the old candidate set.\n  v_is_base := lower(coalesce(a.sport, '')) = ANY (ARRAY['general', 'base']);\n"
OLD_FN_JOIN = "      JOIN public.exercises e ON e.joint_key = al.joint_key_alias\n      WHERE e.sports @> ARRAY['general']::text[]\n"
NEW_FN_JOIN = "      JOIN public.exercises e ON e.joint_key = al.joint_key_alias\n      LEFT JOIN public.exercise_base_copy bc ON bc.exercise_id = e.id\n      WHERE e.sports @> ARRAY['general']::text[]\n        AND NOT (v_is_base AND bc.in_base_library IS FALSE)\n"
for o in (OLD_FN_DECL, OLD_FN_FOUND, OLD_FN_JOIN): assert fndef.count(o) == 1, o
newfn = fndef.replace(OLD_FN_DECL, NEW_FN_DECL).replace(OLD_FN_FOUND, NEW_FN_FOUND).replace(OLD_FN_JOIN, NEW_FN_JOIN)
DASH = "'\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text"
def q(s):
  if s is None: return 'null'
  tag = '$t$'
  assert tag not in s
  return f'{tag}{s}{tag}'
def b(x): return 'true' if x else 'false'
vals = []
for r in st['rows']:
  vals.append(f"  ('{r['exercise_id']}', {b(r['text_override'])}, {q(r['coaching_cue'])}, {r['sets'] if r['sets'] is not None else 'null'}, {q(r['reps'])}, {b(r['in_base_library'])}, {b(r['removed_from_base'])}, '{r['review_status']}', {q(r['review_note'])})")
old_protocol = """    ( SELECT jsonb_agg(jsonb_build_object('joint', p.joint_key, 'rank', p.priority_rank, 'exercise',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.name, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
                    ELSE e.name
                END, 'type', e.exercise_type, 'sets', e.sets, 'reps',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.reps, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
                    ELSE e.reps
                END, 'cue',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.coaching_cue, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
                    ELSE e.coaching_cue
                END) ORDER BY p.priority_rank) AS jsonb_agg
           FROM protocols p
             JOIN exercises e ON e.id = p.exercise_id
          WHERE p.user_id = u.id AND p.assessment_id = a.id) AS protocol,"""
assert old_protocol in viewdef, 'live view text moved'
new_protocol = """    ( SELECT jsonb_agg(jsonb_build_object('joint', p.joint_key, 'rank', p.priority_rank, 'exercise',
                CASE
                    WHEN a.is_base THEN regexp_replace(e.name, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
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
                    END, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
                    ELSE e.reps
                END, 'cue',
                CASE
                    WHEN a.is_base THEN regexp_replace(
                    CASE
                        WHEN bc.exercise_id IS NOT NULL THEN bc.coaching_cue
                        ELSE e.coaching_cue
                    END, '\\s*[\\u2014\\u2013]\\s*'::text, ', '::text, 'g'::text)
                    ELSE e.coaching_cue
                END) ORDER BY p.priority_rank) AS jsonb_agg
           FROM protocols p
             JOIN exercises e ON e.id = p.exercise_id
             LEFT JOIN exercise_base_copy bc ON bc.exercise_id = e.id AND bc.text_override AND a.is_base
          WHERE p.user_id = u.id AND p.assessment_id = a.id AND NOT (a.is_base AND (EXISTS ( SELECT 1
                   FROM exercise_base_copy rb
                  WHERE rb.exercise_id = p.exercise_id AND rb.removed_from_base)))) AS protocol,"""
newview = viewdef.replace(old_protocol, new_protocol)
assert newview != viewdef
c = st['counts']
mig = f"""-- UNAPPLIED. {ID} (Grant 5:09 PM ET + Jim 5:11 PM ET, Nov 30 2026). Lives in supabase/unapplied, so the CLI never pushes it.
-- Apply only through Supabase MCP apply_migration, and only after Jim's yes. Revert: {ID}.revert.sql (same folder).
-- Revert note: the revert puts the old definitions back; it does not touch protocols rows saved while this was live.
--
-- Base-only exercise directions. The 149 exercises rows are shared with the BJJ app (every row is tagged bjj and general),
-- so this migration does NOT change public.exercises at all. It adds:
--   1) public.exercise_base_copy: Base override rows keyed by exercises.id ({c['text_override']} new texts for the rows Base shows,
--      {c['retired_from_base']} duplicate rows taken out of the Base library, {c['quinn_fixed']} rows carrying Quinn's fixes per Grant's 5:17 PM calls).
--   2) public.exercises_base: a security-invoker view = exercises with the Base text where an override exists (shared text
--      otherwise) and the retired rows without 'general' in sports. The Base app reads this view instead of exercises.
--   3) public.rombot_context: the protocol list uses the Base override text for Base assessments only (a.is_base); sport
--      assessments (BJJ) keep exactly the shared exercises text. Every other column is unchanged.
--   4) public.persist_protocols_for_assessment: for Base assessments only, rows retired from the Base library are not
--      candidates (today 6 twin pairs tie on richness and the pick depends on row order). Sport assessments unchanged.
--   5) Jim #3 (Nov 30 2026 5:13 PM CT): the 8 low back moves ({c['removed_from_base']} rows with their twins) are removed from Base:
--      exercise_base_copy.removed_from_base = true (no Base text, out of the Base library), left out of exercises_base, left out
--      of the Base ROMBot protocol list in rombot_context, never picked for a Base protocol. The shared rows stay (BJJ/BB).
-- Not touched: public.exercises rows, existing protocols rows, the BJJ app.
-- Source: supabase/staging/exercise-directions-20261130/base-directions-staging-20261130-v5.json (same rows).

do $guard$
declare t text; s text; v text;
begin
  select md5(string_agg(concat_ws('|',id::text,joint_key,exercise_type,name,coalesce(sets::text,''),coalesce(reps,''),coalesce(coaching_cue,''),coalesce(video_url,'')), E'\\n' order by id)),
         md5(string_agg(id::text||'|'||array_to_string(sports,','), E'\\n' order by id))
    into t, s from public.exercises;
  v := md5(pg_get_viewdef('public.rombot_context'::regclass, true));
  if t is distinct from '{st['live_text_md5_at_build']}' or s is distinct from '{st['live_sports_md5_at_build']}' then
    raise exception 'exercises changed since the staging build (text % sports %); rebuild the staging file first', t, s;
  end if;
  if v is distinct from '{VIEW_MD5}' then
    raise exception 'rombot_context changed since Nov 30 2026 (viewdef md5 %); rebuild this migration first', v;
  end if;
  v := md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc));
  if v is distinct from '{FN_MD5}' then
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
{(','+chr(10)).join(vals)};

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
{newview.rstrip().rstrip(';')};

{newfn.rstrip().rstrip(';')};

do $check$
declare n int; r int; p int; x int;
begin
  select count(*), count(*) filter (where not in_base_library), count(*) filter (where review_note is not null), count(*) filter (where removed_from_base)
    into n, r, p, x from public.exercise_base_copy;
  if n <> {c['rows']} or r <> {c['retired_from_base']} or p <> {c['quinn_fixed']} or x <> {c['removed_from_base']} then
    raise exception 'exercise_base_copy counts % % % %', n, r, p, x;
  end if;
  if exists (select 1 from public.exercises_base where joint_key in ('lumbar_flex','lumbar_flexion','lumbar_ext','lumbar_extension')) then
    raise exception 'a low back move is still in exercises_base';
  end if;
  if (select count(*) from public.exercise_base_copy where text_override) <> {c['text_override']} then
    raise exception 'override count';
  end if;
end $check$;
"""
rev = f"""-- Revert for {ID}.sql. Restores rombot_context to the live definition read Nov 30 2026 (md5 {VIEW_MD5}),
-- drops the Base view and the Base copy table. public.exercises was never changed, so nothing to restore there.
-- v5 (Jim #3, Nov 30 2026 5:13 PM CT): dropping exercise_base_copy also drops the removed_from_base marks, so the 8 low back
-- moves are back to their pre-migration state (shared text, in the library read) after this revert. Nothing else to undo.
create or replace view public.rombot_context with (security_invoker = true) as
{viewdef.rstrip().rstrip(';')};

{fndef.rstrip().rstrip(';')};

drop view if exists public.exercises_base;
drop table if exists public.exercise_base_copy;

do $check$
begin
  if md5(pg_get_viewdef('public.rombot_context'::regclass, true)) is distinct from '{VIEW_MD5}' then
    raise exception 'rombot_context did not return to the Nov 30 2026 definition';
  end if;
  if md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc)) is distinct from '{FN_MD5}' then
    raise exception 'persist_protocols_for_assessment did not return to the Nov 30 2026 definition';
  end if;
end $check$;
"""
os.makedirs(f'{OUT}/supabase/unapplied', exist_ok=True)
os.makedirs(f'{OUT}/supabase/staging/exercise-directions-20261130', exist_ok=True)
os.makedirs(f'{OUT}/supabase/backups/exercise-directions-20261130', exist_ok=True)
open(f'{OUT}/supabase/unapplied/{ID}.sql', 'w').write(mig)
open(f'{OUT}/supabase/unapplied/{ID}.revert.sql', 'w').write(rev)
open(f'{OUT}/supabase/staging/exercise-directions-20261130/base-directions-staging-20261130-v5.json', 'w').write(open('staging/base-directions-staging-20261130-v5.json').read())
# full backup of current rows (all 12 columns) + the live rombot_context view
rows = {r['id']: r for r in json.load(open('rows-annotated.json'))}
extra = {x['id']: x for x in json.load(open('extra-cols.json'))}
cols = ['id','joint_key','exercise_type','name','sets','reps','coaching_cue','contraindications','video_url','citation','created_at','sports']
full = [{k: ({**rows[i], **extra[i]})[k] for k in cols} for i in sorted(rows)]
bk = dict(read_at='2026-11-30 ~5:15 PM ET (read-only, project cqzvqzwwevnflinxgnpp)', text_md5=st['live_text_md5_at_build'], sports_md5=st['live_sports_md5_at_build'],
          extra_cols_md5='2b2d3b96b370eb04ae4e0dfcb3026fa0', count=len(full), rows=full)
open(f'{OUT}/supabase/backups/exercise-directions-20261130/exercises-149-rows-20261130.json', 'w').write(json.dumps(bk, indent=1, ensure_ascii=False) + '\n')
open(f'{OUT}/supabase/backups/exercise-directions-20261130/rombot_context-viewdef-20261130.sql', 'w').write(f'-- Live public.rombot_context (security_invoker=true), pg_get_viewdef(.., true), md5 {VIEW_MD5}, read Nov 30 2026.\n' + viewdef)
open(f'{OUT}/supabase/backups/exercise-directions-20261130/persist_protocols_for_assessment-20261130.sql', 'w').write(f'-- Live public.persist_protocols_for_assessment, pg_get_functiondef, md5 {FN_MD5}, read Nov 30 2026. EXECUTE: postgres, service_role.\n' + fndef)
print('fn md5', FN_MD5)
print('view md5', VIEW_MD5, 'rows', len(full))
