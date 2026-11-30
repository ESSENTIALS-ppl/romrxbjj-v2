# Local PG 17 check of the UNAPPLIED Base directions migration. Nothing here talks to Supabase.
import json, subprocess, hashlib, sys, os
SRV = '/workspace/wt-exercise-directions-server-20261130'
MIG = f'{SRV}/supabase/unapplied/20261130230000_base_exercise_directions.sql'
REV = f'{SRV}/supabase/unapplied/20261130230000_base_exercise_directions.revert.sql'
BK = json.load(open(f'{SRV}/supabase/backups/exercise-directions-20261130/exercises-149-rows-20261130.json'))
VIEW = open('../staging/rombot_context-live-viewdef-20261130.sql').read()
ST = json.load(open(f'{SRV}/supabase/staging/exercise-directions-20261130/base-directions-staging-20261130-v5.json'))
PS = ['psql', '-h', '/tmp', '-p', '54399', '-U', 'postgres', '-v', 'ON_ERROR_STOP=1', '-X', '-q']
def sql(q, db='romrx_test', ok=True, role=None):
  if role: q = f'set role {role}; ' + q
  p = subprocess.run(PS + ['-d', db, '-tA', '-c', q], capture_output=True, text=True)
  if ok and p.returncode: raise SystemExit(f'SQL failed: {q[:200]}\n{p.stderr}')
  return p.stdout.strip() if ok else (p.returncode, p.stderr.strip())
def runfile(f, single=True):
  p = subprocess.run(PS + ['-d', 'romrx_test'] + (['-1'] if single else []) + ['-f', f], capture_output=True, text=True)
  return p.returncode, p.stderr.strip()
R = {}; FAIL = []
def check(name, cond, detail=''):
  R[name] = dict(ok=bool(cond), detail=detail)
  if not cond: FAIL.append(name)
  print(('PASS ' if cond else 'FAIL ') + name + (f'  [{detail}]' if detail else ''))
subprocess.run(PS + ['-d', 'postgres', '-c', 'drop database if exists romrx_test'], check=True)
subprocess.run(PS + ['-d', 'postgres', '-c', 'create database romrx_test'], check=True)
assert runfile('schema.sql')[0] == 0
def lit(v):
  if v is None: return 'null'
  if isinstance(v, list): return 'array[' + ','.join(lit(x) for x in v) + ']::text[]' if v else "'{}'::text[]"
  if isinstance(v, (int, float)): return str(v)
  return '$q$' + str(v) + '$q$'
ins = ['insert into public.exercises (id, joint_key, exercise_type, name, sets, reps, coaching_cue, contraindications, video_url, citation, created_at, sports) values']
ins.append(',\n'.join('(' + ','.join([lit(r['id']), lit(r['joint_key']), lit(r['exercise_type']), lit(r['name']), lit(r['sets']), lit(r['reps']), lit(r['coaching_cue']), lit(r['contraindications']), lit(r['video_url']), lit(r['citation']), lit(r['created_at']), lit(r['sports'])]) + ')' for r in BK['rows']) + ';')
open('load.sql', 'w').write('\n'.join(ins) + f"\ncreate view public.rombot_context with (security_invoker = true) as\n{VIEW.rstrip().rstrip(';')};\n")
assert runfile('load.sql')[0] == 0, runfile('load.sql')
TXT = "select md5(string_agg(concat_ws('|',id::text,joint_key,exercise_type,name,coalesce(sets::text,''),coalesce(reps,''),coalesce(coaching_cue,''),coalesce(video_url,'')), E'\\n' order by id)) from exercises"
SPO = "select md5(string_agg(id::text||'|'||array_to_string(sports,','), E'\\n' order by id)) from exercises"
FULL = "select md5(string_agg(to_jsonb(e)::text, E'\\n' order by id)) from exercises e"
VMD5 = "select md5(pg_get_viewdef('public.rombot_context'::regclass, true))"
check('local copy: exercises text md5 = live e6ddab91', sql(TXT) == BK['text_md5'], sql(TXT))
check('local copy: exercises sports md5 = live 9162c0af', sql(SPO) == BK['sports_md5'], sql(SPO))
check('local copy: rombot_context viewdef md5 = live 5d1e0481', sql(VMD5) == '5d1e048164a311c482a6ba605c023349', sql(VMD5))
full_before = sql(FULL)
byname = {}
for r in BK['rows']: byname.setdefault(r['name'], []).append(r['id'])
LOWBACK_KEYS = {'lumbar_flex', 'lumbar_ext'}
REMOVED = {o['exercise_id'] for o in ST['rows'] if o.get('removed_from_base')}
def full(p): return [r['id'] for r in BK['rows'] if r['id'].startswith(p)][0]
MOVES = [full(x) for x in ['3619e4fa', '95482802', '52c4c698', '7aaaa144', '044c7c8f', '8c7c4582', 'f6fd28fb']] + [i for i in byname['SCM (Sternocleidomastoid) Stretch'] if any(o['exercise_id'] == i and o['text_override'] for o in ST['rows'])][:1] + [full('cff4700b'), full('6935f410')]
UB, UJ, AB, AJ = '00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000b2', '00000000-0000-0000-0000-0000000000a2'
fx = [f"insert into users values ('{UB}','Base Test',null,null,'athlete','active'),('{UJ}','BJJ Test','blue',null,'athlete','active');",
      f"insert into assessments values ('{AB}','{UB}',now(),80,50,null,false,null,'general',null),('{AJ}','{UJ}',now(),80,50,null,false,null,'bjj',null);"]
for k, m in enumerate(MOVES):
  jk = [r for r in BK['rows'] if r['id'] == m][0]['joint_key']
  fx.append(f"insert into protocols (assessment_id,user_id,exercise_id,joint_key,priority_rank) values ('{AB}','{UB}','{m}','{jk}',{k+1}),('{AJ}','{UJ}','{m}','{jk}',{k+1});")
sql('\n'.join(fx))
FN = open('../staging/persist_protocols_for_assessment-live-20261130.sql').read()
STUB = "create function public.protocol_joint_ranking(p_assessment_id uuid) returns table(joint_key text, priority_rank integer) language sql stable as $f$ select k, n::int from unnest(array['hip_er','hip_ir','hip_abd','hip_flex','shoulder_er','shoulder_flex','ankle_df','lumbar_flex','lumbar_ext','cervical_rot','cervical_flex','cervical_ext','cervical_lat']) with ordinality as t(k, n) $f$;"
open('fn.sql', 'w').write(STUB + '\n' + FN.rstrip().rstrip(';') + ';\n')
assert runfile('fn.sql')[0] == 0, runfile('fn.sql')
check('local copy: persist_protocols_for_assessment md5 = live c664f74c', sql("select md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc))") == 'c664f74c007de78be1959465bea72b4b')
PB, PJ = '00000000-0000-0000-0000-0000000000b3', '00000000-0000-0000-0000-0000000000a3'
sql(f"insert into assessments values ('{PB}','{UB}',now()-interval '1 day',80,50,null,false,null,'general','quick'),('{PJ}','{UJ}',now()-interval '1 day',80,50,null,false,null,'bjj','quick');")
def picks(aid):
  sql(f"select persist_protocols_for_assessment('{aid}')")
  return json.loads(sql(f"select coalesce(json_agg(json_build_object('k',joint_key,'id',exercise_id) order by joint_key, exercise_id),'[]') from protocols where assessment_id='{aid}'"))
picks_before = {'base': picks(PB), 'bjj': picks(PJ)}
CTX = "select coalesce(json_agg(to_jsonb(c) - 'assessed_at' order by user_id),'[]') from rombot_context c where user_id in ('%s','%s')" % (UB, UJ)
before = json.loads(sql(CTX))
lib_q = "select coalesce(json_agg(json_build_object('id',id,'joint_key',joint_key,'exercise_type',exercise_type,'name',name,'sets',sets,'reps',reps,'coaching_cue',coaching_cue) order by id),'[]') from %s where sports @> array['general']"
lib_before = json.loads(sql(lib_q % 'exercises'))
# ---- apply
rc, err = runfile(MIG)
check('migration applies cleanly in one transaction', rc == 0, err[-300:])
after = json.loads(sql(CTX))
check('exercises table untouched (text md5)', sql(TXT) == BK['text_md5'])
check('exercises table untouched (sports md5)', sql(SPO) == BK['sports_md5'])
check('exercises table untouched (every column, every row)', sql(FULL) == full_before)
b = {r['user_id']: r for r in before}; a = {r['user_id']: r for r in after}
check('BJJ user: rombot_context row byte-identical (all columns incl. protocol)', json.dumps(b[UJ], sort_keys=True) == json.dumps(a[UJ], sort_keys=True))
check('Base user: every column except protocol identical', json.dumps({k: v for k, v in b[UB].items() if k != 'protocol'}, sort_keys=True) == json.dumps({k: v for k, v in a[UB].items() if k != 'protocol'}, sort_keys=True))
ov = {o['exercise_id']: o for o in ST['rows']}
import re
def nd(s): return None if s is None else re.sub(r'\s*[\u2014\u2013]\s*', ', ', s)
ok = True; det = []
for p in a[UB]['protocol']:
  m = MOVES[p['rank'] - 1]; o = ov.get(m); sh = [r for r in BK['rows'] if r['id'] == m][0]
  if o and o['text_override']: want = (o['sets'], nd(o['reps']), nd(o['coaching_cue']))
  else: want = (sh['sets'], nd(sh['reps']), nd(sh['coaching_cue']))
  got = (p['sets'], p['reps'], p['cue'])
  if got != want: ok = False; det.append(m[:8])
check('Base user: ROMBot protocol = Base override text, shared text where no override', ok, ','.join(det) or f'{len(a[UB]["protocol"])} moves')
fb = [p for p in a[UB]['protocol'] if MOVES[p['rank'] - 1] == full('cff4700b')][0]
rem = [p['exercise'] for p in a[UB]['protocol'] if MOVES[p['rank'] - 1] in REMOVED]
check('Base ROMBot: no low back move in the Base protocol list (Jim #3); BJJ still lists them', not rem and sum(MOVES[p['rank'] - 1] in REMOVED for p in a[UJ]['protocol']) == sum(m in REMOVED for m in MOVES) > 0, f'base leftovers {rem}')
check('fallback row cff4700b (no Base override) keeps shared text', fb['cue'] == [r for r in BK['rows'] if r['id'] == full('cff4700b')][0]['coaching_cue'])
check('rombot_context keeps security_invoker=true', sql("select array_to_string(reloptions, ',') from pg_class where oid='public.rombot_context'::regclass") == 'security_invoker=true')
check('exercises_base is security_invoker', sql("select array_to_string(reloptions, ',') from pg_class where oid='public.exercises_base'::regclass") == 'security_invoker=true')
# ---- Base library through the view, twin-swap simulation (client dedupe rule)
ALIASES = {'hip_er': ['hip_er'], 'hip_ir': ['hip_ir'], 'hip_abd': ['hip_abd', 'hip_abduction'], 'hip_flex': ['hip_flex', 'hip_flexion'], 'shoulder_er': ['shoulder_er'], 'shoulder_flex': ['shoulder_flex', 'shoulder_flexion'], 'ankle_df': ['ankle_df'], 'lumbar_flex': ['lumbar_flex', 'lumbar_flexion'], 'lumbar_ext': ['lumbar_ext', 'lumbar_extension'], 'cervical_rot': ['cervical_rot', 'cervical_rotation'], 'cervical_flex': ['cervical_flex', 'cervical_flexion'], 'cervical_ext': ['cervical_ext', 'cervical_extension'], 'cervical_lat': ['cervical_lat', 'cervical_lateral_flexion']}
def score(r): return (2 if r['sets'] else 0) + len(r['reps'] or '') + len(r['coaching_cue'] or '')
def winners(rows):
  out = {}; ties = 0; dup = 0
  for key, al in ALIASES.items():
    by = {}
    for r in rows:
      if r['joint_key'] not in al: continue
      k = (r['name'].strip().lower(), r['exercise_type'])
      if k not in by: by[k] = r
      else:
        dup += 1
        if score(r) == score(by[k]): ties += 1
        if score(r) > score(by[k]): by[k] = r
    for k, r in by.items(): out[(key,) + k] = r['id']
  return out, ties, dup
lib_after = json.loads(sql(lib_q % 'exercises_base'))
wb, _, dupb = winners(lib_before); wa, ties, dupa = winners(lib_after)
LIVE_LIB = {r['id'] for r in json.load(open('../rows-annotated.json')) if r['lib']}  # the 76 the live app shows (audit read)
tie_note = [k for k in wb if wb[k] not in LIVE_LIB]
wb = {k: (v if v in LIVE_LIB else [r['id'] for r in lib_before if (r['name'].strip().lower(), r['exercise_type']) == k[1:] and r['id'] in LIVE_LIB and r['joint_key'] in ALIASES[k[0]]][0]) for k, v in wb.items()}
swaps = [k for k in wb if k[0] not in LOWBACK_KEYS and wa.get(k) != wb[k]]
gone = [k for k in wb if k not in wa]
check('Base library rows: 149 before, 96 after (45 retired twins + 8 low back rows removed; Jim #3)', len(lib_before) == 149 and len(lib_after) == 96, f'{len(lib_before)} -> {len(lib_after)}')
check('twin-swap simulation: 0 swaps; 76 shown before, 68 after = the 76 minus exactly the 8 low back moves', not swaps and len(wb) == 76 and len(wa) == 68 and set(wa.values()) <= set(wb.values()) and len(gone) == 8 and all(k[0] in LOWBACK_KEYS for k in gone) and not any(k[0] in LOWBACK_KEYS for k in wa), f'{len(wb)} shown before, {len(wa)} after, swaps {len(swaps)}, gone {sorted(k[1] for k in gone)}; {len(tie_note)} exact ties today resolved by row order')
check('Supine Knee-to-Chest Stretch (hip move) is kept in the Base library', any(k[1] == 'supine knee-to-chest stretch' for k in wa))
check('exercises_base has no low back row at all (14 removed rows not readable by id either)', sql("select count(*) from exercises_base where joint_key in ('lumbar_flex','lumbar_flexion','lumbar_ext','lumbar_extension')") == '0' and sql('select count(*) from exercises_base where id in (%s)' % ','.join(f"'{i}'" for i in REMOVED)) == '0' and len(REMOVED) == 14)
check('no duplicate name+type left in any Base joint group (no tie-break needed)', dupa == 0 and ties == 0, f'duplicates before {dupb}, after {dupa}')
lib_ids = set(wa.values())
check('the 68 shown library ids all have a Base text override', all(ov.get(i, {}).get('text_override') for i in lib_ids))
saved_by_id = json.loads(sql("select coalesce(json_agg(id),'[]') from exercises_base where id in (%s)" % ','.join(f"'{o['exercise_id']}'" for o in ST['rows'] if o['shown_in_base_today'] and not o['in_base_library'])))
check('the 4 saved-protocol rows retired from the library still load by id with Base text', len(saved_by_id) == 4)
picks_after = {'base': picks(PB), 'bjj': picks(PJ)}
check('protocol save, BJJ assessment: same picks before and after', picks_before['bjj'] == picks_after['bjj'], f"{len(picks_after['bjj'])} picks")
bad = [p['id'][:8] for p in picks_after['base'] if not ov.get(p['id'], {}).get('text_override') or not ov[p['id']]['in_base_library']]
check('protocol save, Base assessment: every pick is a Base library row with Base text', not bad, f"{len(picks_after['base'])} picks, bad {bad}")
nm = {r['id']: r['name'] for r in BK['rows']}

pbk = [p for p in picks_before['base'] if p['k'] not in LOWBACK_KEYS]
check('protocol save, Base assessment: never picks a low back move (Jim #3)', not any(p['id'] in REMOVED or p['k'] in LOWBACK_KEYS for p in picks_after['base']), f"before had {len(picks_before['base']) - len(pbk)} low back picks (test stub ranks low back; live never does)")
chk_pairs = list(zip(sorted(pbk, key=lambda p: (p['k'], nm[p['id']])), sorted(picks_after['base'], key=lambda p: (p['k'], nm[p['id']]))))
chg = [(x['id'][:8], y['id'][:8], nm[x['id']]) for x, y in chk_pairs if x['id'] != y['id']]
check('protocol save, Base assessment: only same-name twin ids can differ (no movement change)', len(pbk) == len(picks_after['base']) and all(nm[a_] == nm[b_] for a_, b_ in [(x['id'], y['id']) for x, y in chk_pairs]), f'id changes {chg}')
old_bad = [p['id'][:8] for p in picks_before['base'] if not ov.get(p['id'], {}).get('text_override')]
check('why change 4 is needed: the old function on a Base assessment picks tied twins that have no Base text', len(old_bad) > 0, f'old picks without Base text: {old_bad}')
# ---- RLS / grants
check('anon can read exercises_base (149 minus 14 removed)', sql('select count(*) from exercises_base', role='anon') == '135')
check('anon can read exercise_base_copy', sql('select count(*) from exercise_base_copy', role='anon') == str(len(ST['rows'])))
rc1, e1 = sql(f"insert into exercise_base_copy (exercise_id,text_override,review_status) values ('{full('cff4700b')}',false,'PROPOSED')", ok=False, role='authenticated')
check('authenticated cannot write exercise_base_copy', rc1 != 0, e1[:80])
rc2, e2 = sql("update exercise_base_copy set reps='x'", ok=False, role='anon')
check('anon cannot write exercise_base_copy', rc2 != 0, e2[:80])
json.dump(dict(moves=MOVES, base_before=b[UB]['protocol'], base_after=a[UB]['protocol'], bjj_before=b[UJ]['protocol'], bjj_after=a[UJ]['protocol']), open('rombot-context-before-after.json', 'w'), indent=1, ensure_ascii=False)
# ---- revert
rc, err = runfile(REV)
check('revert applies cleanly', rc == 0, err[-200:])
check('revert: persist_protocols_for_assessment md5 back to live c664f74c', sql("select md5(pg_get_functiondef('public.persist_protocols_for_assessment'::regproc))") == 'c664f74c007de78be1959465bea72b4b')
check('revert: rombot_context viewdef md5 back to live 5d1e0481', sql(VMD5) == '5d1e048164a311c482a6ba605c023349')
check('revert: exercises_base and exercise_base_copy gone', sql("select coalesce(to_regclass('public.exercises_base')::text,'') || coalesce(to_regclass('public.exercise_base_copy')::text,'')") == '')
check('revert: exercises untouched', sql(FULL) == full_before)
check('revert: rombot_context rows identical to before', json.dumps(json.loads(sql(CTX)), sort_keys=True) == json.dumps(before, sort_keys=True))
# ---- guard: refuses if exercises changed since the staging build
open('guard.sql', 'w').write(f"update public.exercises set reps = reps || ' ' where id = '{full('cff4700b')}';\n\\i {MIG}\n")
rc, err = runfile('guard.sql')
check('guard: migration refuses when exercises text changed (and rolls back)', rc != 0 and 'exercises changed since the staging build' in err and sql(FULL) == full_before, err.splitlines()[-1][:120] if err else '')
rc, err = runfile(MIG)
check('re-apply after revert works', rc == 0, err[-200:])
json.dump(dict(picks_before=picks_before, picks_after=picks_after, results=R, fail=FAIL, swaps=len(swaps), shown_before=len(wb), shown_after=len(wa), lib_rows_before=len(lib_before), lib_rows_after=len(lib_after)), open('db-test-results.json', 'w'), indent=1)
print('FAILURES:', FAIL)
sys.exit(1 if FAIL else 0)
