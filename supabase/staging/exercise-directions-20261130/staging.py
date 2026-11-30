# Builds the Base directions staging file (Grant 5:09 PM + Jim 5:11 PM ET, Nov 30 2026).
# Base-only override rows keyed by exercises.id. The shared exercises table (BJJ reads it) is never changed.
import json, re, hashlib
A = {r['id']: r for r in json.load(open('audit-rows.json'))}
RETIRE = set(json.load(open('retire-from-base.json')))
X = {x['id']: x for x in json.load(open('extra-cols.json'))}
QUINN_SHA = '2c8ca7758b6c771e40a4a5f79f19d124534936a259cbbf3770822f0243a150b6'
STACY_SHA = '12a6a0a869267be5855a69d4668effe1862106f4bd71bf7405d4c10c20388aa1'
NECK = ['fcc8298f', '313524e1', '862bba51', '95482802', 'aebbe43d']
def neck_card(cur):
  # Grant call 2 (legal condition) + Quinn A/d1: live Stacy-cleared text with only the repeated title and Dose lines removed.
  # Purpose line, steps and safety stay word for word.
  parts = cur.split('\n\n')
  assert parts[1].startswith('Purpose: ') and parts[2].startswith('Dose: ') and parts[3].startswith('Steps:'), parts[:4]
  return '\n\n'.join([parts[1]] + parts[3:])
TFL = '1. Lie on your side with the roller under the outside of your hip.\n2. Roll slowly from the hip to mid-thigh.\n3. Turn your body a little forward or back to reach different angles.\n4. Switch sides.'
KTC = '1. Lie on your back and pull one knee toward your chest with both hands.\n2. Keep your lower back flat and gently pull toward the same-side shoulder, then hold the stretch.\n3. Switch sides.'
MCK = '10 reps'  # Jim's answer #1 (6:01 PM ET): the 'every 2 hours' line is dropped; was '10 reps, can repeat every 2 hours if rehabbing' (Grant call 3)
# id8 -> (cue or None=keep proposal, 'CUR'=keep live cue; dose or None=keep proposal, 'CUR'=keep live dose; why)
FIX = {
  **{i: ('NECK', None, 'Grant call 2 + Quinn table A / d1: Purpose line and Stacy-cleared steps restored word for word (title and Dose lines removed only).') for i in NECK},
  '52c4c698': (None, '3 sets x 5-8 slow reps', 'Grant call 1 / Quinn b: dose "3 sets x 5-8 slow reps" (DB sets = 3, source and twin agree).'),
  '8c7c4582': (None, '10-15 reps', 'Grant call 1 / Quinn b: dose "10-15 reps" (library "10-15 cycles", 1 cycle = 1 rep).'),
  '7aaaa144': (TFL, '60-90 sec each side', "Grant call 1 / Quinn c: same text as its pair f9051220."),
  'f9051220': (TFL, '60-90 sec each side', "Quinn c: pair text (unchanged from the v1 proposal)."),
  '82b5d769': (KTC, '30-60 sec each side', "Grant call 1 / Quinn c: same text as its pair 4b649dfc."),
  '4b649dfc': (KTC, '30-60 sec each side', "Quinn c: pair text (unchanged from the v1 proposal)."),
  '3619e4fa': (None, MCK, 'Grant call 3 + Jim #1 (6:01 PM ET): dose "10 reps" exactly (the every 2 hours line dropped).'),
  '044c7c8f': ('CUR+SW', 'CUR', 'Grant call 5: shown row keeps its current wording (cue and dose); Grant 5:37 PM ET: "Switch sides." added as the last step, no other word changed.'),
}
# Grant call 3 names the twin 6935f410 too. It is retired from Base (not shown), so this is a Base-only dose override;
# its cue stays the shared text and BJJ is unaffected.
TWIN_DOSE = {'6935f410': (MCK, 'Grant call 3 + Jim #1 (6:01 PM ET): dose "10 reps" exactly. Not shown in Base (retired); cue stays the shared text; BJJ unaffected.')}
# Jim #4 (6:01 PM ET): the library line on twin e084514e ("Rotate foot inward against band") conflicts with the app's Hip IR
# wording (044c7c8f: the foot turns out as the hip turns in). Base-only override of that one sentence; every other word and the
# dose stay the shared text. Shared row unchanged (BJJ reads it; BJJ needs its own call). Stays out of the Base library.
HIPIR_OLD = 'Rotate foot inward against band, let band assist return.'
HIPIR_NEW = 'Turn your foot out against the band so your hip turns in. Let band assist return.'
# Jim #3 (5:13 PM CT): the 8 low back moves (14 rows with their twins; LUMBAR-CHECK-v1) are removed from Base.
LOW_BACK = {'3619e4fa', '6935f410', '395d553a', 'c9e1e01d', '4440d1af', '8c7c4582', '83f979bc', '200002ba', 'feeade31', '32e00071', 'e946a1f2', '183cbb16', '71dc7ae3', '52c4c698'}
TWIN_LINE = {'e084514e': (HIPIR_OLD, HIPIR_NEW, 'Jim #4 (6:01 PM ET): direction line matched to the app wording (044c7c8f); other words and dose unchanged. Base only; shared text unchanged, BJJ needs its own call.')}
def split(dose):
  d = (dose or '').strip()
  m = re.match(r'^(\d+) sets x (.+)$', d)
  if m: return int(m.group(1)), m.group(2)
  return None, (d or None)
def show(sets, reps): return f'{sets} sets x {reps}' if sets and reps else (reps or '')
rows = []
for i in sorted(set(i for i, r in A.items() if r['reachable']) | RETIRE):
  r = A[i]; reach = r['reachable']
  o = dict(exercise_id=i, name=r['name'], joint_key=r['joint_key'], exercise_type=r['type'], shown_in_base_today=reach,
           text_override=reach, in_base_library=i not in RETIRE, review_status='PROPOSED', review_note=None,
           coaching_cue=None, sets=None, reps=None,
           shared=dict(sets=r['sets'], reps=r['reps'], coaching_cue=r['cur_cue'] or None))
  if reach:
    o['coaching_cue'] = r['new_cue']
    o['sets'], o['reps'] = split(r['new_dose'])
    assert show(o['sets'], o['reps']) == r['new_dose'], i
    o['v1_proposal'] = dict(coaching_cue=r['new_cue'], dose=r['new_dose'])
    f = FIX.get(i[:8])
    if f:
      cue, dose, why = f
      if cue == 'NECK': o['coaching_cue'] = neck_card(r['cur_cue'])
      elif cue == 'CUR': o['coaching_cue'] = r['cur_cue']
      elif cue == 'CUR+SW': o['coaching_cue'] = r['cur_cue'] + '\nSwitch sides.'
      elif cue: o['coaching_cue'] = cue
      if dose == 'CUR': o['sets'], o['reps'] = r['sets'], r['reps']
      elif dose: o['sets'], o['reps'] = split(dose)
      o['review_note'] = why
  elif i[:8] in TWIN_DOSE:
    dose, why = TWIN_DOSE[i[:8]]
    o['text_override'] = True; o['coaching_cue'] = r['cur_cue'] or None; o['sets'], o['reps'] = split(dose); o['review_note'] = why
  elif i[:8] in TWIN_LINE:
    old, new, why = TWIN_LINE[i[:8]]
    assert (r['cur_cue'] or '').count(old) == 1, i
    o['text_override'] = True; o['coaching_cue'] = r['cur_cue'].replace(old, new); o['sets'], o['reps'] = r['sets'], r['reps']; o['review_note'] = why
  o['removed_from_base'] = False
  if i[:8] in LOW_BACK:
    # Jim #3 (5:13 PM CT): low back is not measured, so these moves leave Base. Base text dropped (earlier Base edits superseded),
    # out of the Base library and out of every Base read (exercises_base, Base ROMBot). Shared row untouched (BJJ/BB read it).
    was = show(o['sets'], o['reps']) if o['text_override'] else None
    o.update(text_override=False, coaching_cue=None, sets=None, reps=None, in_base_library=False, removed_from_base=True,
             review_note='Jim #3 (5:13 PM CT): removed from Base (low back is not measured). Earlier Base edits superseded' + (f' (last Base dose: "{was}")' if was else '') + '. Shared text unchanged; BJJ/BB unaffected.')
  rows.append(o)
doc = dict(name='base-directions-staging-20261130-v5', scope='ROMRx Base only (Base app + Base ROMBot). BJJ keeps the shared exercises text.',
           source='AUDIT-20261130-v1 proposals + QUINN-REVIEW-v1 (sha256 '+QUINN_SHA[:8]+') fixes per Grant 5:17 PM ET calls 1-5 and 5:37 PM ET (Hip IR Switch sides); Jim 6:01 PM ET #1 (McKenzie dose "10 reps") and #4 (Hip IR twin e084514e direction line, Base only); Jim 5:13 PM CT #3 (8 low back moves removed from Base, McKenzie edit superseded); neck text per Stacy neck5-final-text-20261103 (sha256 '+STACY_SHA[:8]+')',
           live_text_md5_at_build='e6ddab91e6a22ad9a2de51d114e94b6b', live_sports_md5_at_build='9162c0af5f5f2fc1fff9e1f0f6dd0627',
           counts=dict(rows=len(rows), text_override=sum(o['text_override'] for o in rows), retired_from_base=sum(not o['in_base_library'] for o in rows),
                       quinn_fixed=sum(bool(o['review_note']) for o in rows), removed_from_base=sum(o['removed_from_base'] for o in rows),
                       shown_in_base_after=sum(o['shown_in_base_today'] and not o['removed_from_base'] for o in rows),
                       library_moves_after=sum(o['shown_in_base_today'] and o['in_base_library'] for o in rows)),
           rows=rows)
s = json.dumps(doc, indent=1, ensure_ascii=False) + '\n'
open('staging/base-directions-staging-20261130-v5.json', 'w').write(s)
print(doc['counts'], hashlib.sha256(s.encode()).hexdigest()[:12])
