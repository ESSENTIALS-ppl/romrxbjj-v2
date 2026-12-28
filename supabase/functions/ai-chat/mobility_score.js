// GENERATED from client-src/score_entry.ts (romrx-io-web tag frozen-20261124/fg-08-mybody-progress-v2, 311538a1). Do not edit.

// app/src/lib/lumbarFlag.ts
var LUMBAR_KEYS = ["lumbar_flex", "lumbar_ext"];
function isLumbarKey(key) {
  return LUMBAR_KEYS.includes(key);
}

// app/src/lib/mobilityBands.ts
var BAND_FULL = {
  1: "Needs focus",
  2: "Building",
  3: "Steady"
};
var BAND_CHIP = BAND_FULL;
var JOINT_SCORE_TARGETS = {
  // Sources (range-proposal.md, Oct 21 2026; pooled mean minus 1 SD, WITH Wadhwa 2024 for the neck):
  //   hip ER / hip IR: Simoneau 1998 (PMID 9742472) + Roach 1991 (PMID 1881956).
  //   hip abduction 40: Oct 6 value, not in range-proposal.md (no position-matched paper); no typical range shown.
  //   shoulder flexion: Gill 2020 (PMID 33046038).
  //   ankle knee-to-wall: McBride 2026 (PMID 41723909), all ages.
  //   neck side bend / flexion / extension: Tousignant-Laflamme 2013 (PMID 23829201), Wolan-Nieroda 2020
  //     (PMID 32626769), Canovas-Ambit 2021 (PMID 33868830), Wadhwa 2024 (PMID 39677250).
  //   neck rotation 70: Oct 6 value, not in range-proposal.md.
  //   shoulder ER 85 (Oct 6 8:19 PM, Jim-approved, Quinn): Base is back to the STANDING goal-post test (arm out at 90,
  //     elbow bent). Replaces 40 (lying tucked-elbow test, 11:45 AM). No typical range is shown on screen (Stacy).
  // RANGE RESET (Jim Oct 21 2026 4:15 PM ET, range-proposal.md): target = pooled mean minus 1 SD = step normalLow, so the
  //   'Typical range' text and scoring agree (fixes neck 53/64 shown vs 50/60 scored). WITH Wadhwa 2024 for the neck.
  //   hip ER 23 / IR 24: Simoneau 1998 (PMID 9742472) + Roach 1991 (PMID 1881956). shoulder flexion 141: Gill 2020 (PMID 33046038).
  //   ankle 6.1 cm: McBride 2026 (PMID 41723909), all ages. neck side bend 37, flexion 39, extension 48: Tousignant-Laflamme 2013
  //   (PMID 23829201), Wolan-Nieroda 2020 (PMID 32626769), Canovas-Ambit 2021 (PMID 33868830), Wadhwa 2024 (PMID 39677250).
  //   Unchanged: hip abduction 40, hip flexion 70 (Straight-Leg Raise, Decision 1 lock), shoulder ER 85, neck rotation 70, lumbar. 90% Building rule unchanged.
  // Mirrored in public.compute_joint_scores() and romrxbjj-v2 compute-tiers JOINT_TARGETS + submit-lead-assessment email.ts BAND_JOINTS.
  hip_er: 23,
  hip_ir: 24,
  hip_abd: 40,
  hip_flex: 70,
  shoulder_er: 85,
  shoulder_flex: 141,
  ankle_df: 6.1,
  cervical_rot: 70,
  cervical_lat: 37,
  lumbar_flex: 60,
  lumbar_ext: 25,
  cervical_flex: 39,
  cervical_ext: 48
};
var HIP_FLEX_UNSCORED_FALLBACK = false;
var UNSCORED_JOINT_KEYS = HIP_FLEX_UNSCORED_FALLBACK ? /* @__PURE__ */ new Set(["hip_flex"]) : /* @__PURE__ */ new Set();
function isUnscoredJoint(jointKey) {
  return UNSCORED_JOINT_KEYS.has(jointKey.replace(/_(l|r)$/, ""));
}
function bandScoreFromJointScore(score) {
  if (score === 1 || score === "1" || score === "at_risk" || score === "red" || score === "needs_focus") {
    return 1;
  }
  if (score === 2 || score === "2" || score === "building" || score === "yellow") {
    return 2;
  }
  if (score === 3 || score === "3" || score === "steady" || score === "green") {
    return 3;
  }
  return null;
}
var NARROW_BAND_CONFIG = {
  // Jim Oct 21 4:38 PM ET (via Grant 4:56 PM): "Drop the T1 buffers on the reset moves." Hip ER, hip IR,
  // neck side bend, neck flexion, neck extension, ankle and shoulder flexion now use the range reset
  // targets with NO buffer. Only the joints that were not reset keep their T1 buffer.
  hip_abd: { steady: 2, building: 0 },
  cervical_rot: { steady: 5, building: 5 },
  shoulder_er: { steady: 5, building: 5 }
};
var NO_BUFFER = { steady: 0, building: 0 };
function narrowBuffers(jointKey) {
  return NARROW_BAND_CONFIG[jointKeyBase(jointKey)] ?? NO_BUFFER;
}
function fx(n) {
  return Math.round(n * 1e6);
}
function bandScoreForJoint(jointKey, worse, target) {
  if (!(target > 0) || !Number.isFinite(worse)) return 1;
  const b = narrowBuffers(jointKey);
  if (fx(worse + b.steady) >= fx(target)) return 3;
  if (fx(worse + b.building) * 10 >= fx(target) * 9) return 2;
  return 1;
}
function worstBandScore(scores) {
  let worst = null;
  for (const s of scores) {
    if (s == null) continue;
    if (worst == null || s < worst) worst = s;
  }
  return worst;
}
function jointKeyBase(key) {
  return key.replace(/_(l|r)$/, "");
}
function normalizeJointScoreKey(row) {
  const raw = row.joint_key ?? row.joint;
  if (!raw) return null;
  return jointKeyBase(String(raw));
}
function bandMapFromJointScores(rows) {
  const map = /* @__PURE__ */ new Map();
  if (!rows) return map;
  for (const row of rows) {
    const key = normalizeJointScoreKey(row);
    const band = bandScoreFromJointScore(row.score);
    if (key && band != null && !isUnscoredJoint(key)) map.set(key, band);
  }
  return map;
}
function bandForJointKey(jointKey, scoreMap, measured) {
  const base = jointKeyBase(jointKey);
  if (isUnscoredJoint(base)) return null;
  const fromDb = scoreMap.get(base);
  if (fromDb != null) return fromDb;
  const target = JOINT_SCORE_TARGETS[base];
  if (target == null || !measured) return null;
  const worse = worseSideValue(measured);
  if (worse == null) return null;
  return bandScoreForJoint(base, worse, target);
}
var BAND_LEGEND = [
  { score: 1, full: BAND_FULL[1], chip: BAND_CHIP[1] },
  { score: 2, full: BAND_FULL[2], chip: BAND_CHIP[2] },
  { score: 3, full: BAND_FULL[3], chip: BAND_CHIP[3] }
];
var ASSESSMENT_JOINTS = [
  { key: "hip_er", l: "hip_er_l", r: "hip_er_r" },
  { key: "hip_ir", l: "hip_ir_l", r: "hip_ir_r" },
  { key: "hip_abd", l: "hip_abd_l", r: "hip_abd_r" },
  { key: "hip_flex", l: "hip_flex_l", r: "hip_flex_r" },
  { key: "shoulder_er", l: "shoulder_er_l", r: "shoulder_er_r" },
  { key: "shoulder_flex", l: "shoulder_flex_l", r: "shoulder_flex_r" },
  { key: "ankle_df", l: "ankle_df_l", r: "ankle_df_r" },
  { key: "cervical_rot", l: "cervical_rot_l", r: "cervical_rot_r" },
  { key: "cervical_lat", l: "cervical_lat_l", r: "cervical_lat_r" },
  { key: "lumbar_flex", single: "lumbar_flex" },
  { key: "lumbar_ext", single: "lumbar_ext" },
  { key: "cervical_flex", single: "cervical_flex" },
  { key: "cervical_ext", single: "cervical_ext" }
];
function toNum(v) {
  if (v == null || v === "") return null;
  const n = typeof v === "number" ? v : Number(v);
  return Number.isFinite(n) ? n : null;
}
function jointBandsForAssessment(assessment, jointScores) {
  const map = bandMapFromJointScores(jointScores);
  if (!assessment) return map;
  const rec = assessment;
  for (const j of ASSESSMENT_JOINTS) {
    if (map.has(j.key)) continue;
    const band = bandForJointKey(j.key, map, {
      left: j.l ? toNum(rec[j.l]) : null,
      right: j.r ? toNum(rec[j.r]) : null,
      midline: j.single ? toNum(rec[j.single]) : null
    });
    if (band != null) map.set(j.key, band);
  }
  return map;
}
function overallBandForAssessment(assessment, jointScores) {
  return worstBandScore([...jointBandsForAssessment(assessment, jointScores).entries()].filter(([k]) => !isLumbarKey(k)).map(([, b]) => b));
}
function displayPercent(rawFloor, band, narrow = false) {
  if (narrow) return Math.max(0, Math.min(100, rawFloor));
  if (band === 3 && rawFloor < 100) return Math.max(0, rawFloor);
  return clampPercentToBand(rawFloor, band);
}
function clampPercentToBand(pct, band) {
  if (band === 3) return 100;
  if (band === 2) return Math.max(90, Math.min(pct, 99));
  return Math.max(0, Math.min(pct, 89));
}
function worseSideValue(measured) {
  if (measured.midline != null) return measured.midline;
  if (measured.left != null && measured.right != null) return Math.min(measured.left, measured.right);
  if (measured.left != null) return measured.left;
  if (measured.right != null) return measured.right;
  return null;
}
function cappedRatioPct(worse, target) {
  if (worse == null || !Number.isFinite(worse) || target == null || !(target > 0)) return null;
  return Math.min(1, Math.max(0, worse / target)) * 100;
}
function measuredFor(rec, j) {
  return {
    left: j.l ? toNum(rec[j.l]) : null,
    right: j.r ? toNum(rec[j.r]) : null,
    midline: j.single ? toNum(rec[j.single]) : null
  };
}
function mobilityScoreForAssessment(assessment, jointScores) {
  const rec = assessment ?? {};
  let sum = 0;
  let n = 0;
  for (const j of ASSESSMENT_JOINTS) {
    if (isUnscoredJoint(j.key)) continue;
    if (isLumbarKey(j.key)) continue;
    const p = cappedRatioPct(worseSideValue(measuredFor(rec, j)), JOINT_SCORE_TARGETS[j.key]);
    if (p == null) continue;
    sum += p;
    n += 1;
  }
  if (n === 0) return 100;
  const s = Math.floor(sum / n);
  const band = overallBandForAssessment(assessment, jointScores) ?? 3;
  return displayPercent(s, band);
}
function mobilityRawScoreForAssessment(assessment) {
  const rec = assessment ?? {};
  let sum = 0;
  let n = 0;
  for (const j of ASSESSMENT_JOINTS) {
    if (isUnscoredJoint(j.key)) continue;
    if (isLumbarKey(j.key)) continue;
    const p = cappedRatioPct(worseSideValue(measuredFor(rec, j)), JOINT_SCORE_TARGETS[j.key]);
    if (p == null) continue;
    sum += p;
    n += 1;
  }
  return n === 0 ? 100 : Math.floor(sum / n);
}

// app/src/lib/hipFlexCutoverState.ts
var scoredAtMs = null;
var listeners = /* @__PURE__ */ new Set();
function setHipFlexScoredAtMs(v) {
  if (v === scoredAtMs) return;
  scoredAtMs = v;
  listeners.forEach((f) => f());
}
function hipFlexScoredFor(a) {
  const cut = scoredAtMs;
  if (cut == null) return false;
  const rec = a;
  const t = Date.parse(String(rec.assessed_at ?? rec.created_at ?? ""));
  if (!Number.isFinite(t)) return true;
  return t >= cut;
}

// app/src/lib/hipFlexGate.ts
var HIP_FLEX_FIELDS = ["hip_flex_l", "hip_flex_r"];
function gateAssessment(a, hipScoredIds) {
  if (!a) return null;
  if (hipFlexScoredFor(a)) return a;
  const id = a.id;
  if (typeof id === "string" && hipScoredIds?.has(id)) return a;
  const rec = { ...a };
  for (const k of HIP_FLEX_FIELDS) if (k in rec) rec[k] = null;
  if (Array.isArray(rec.worst_joints)) rec.worst_joints = rec.worst_joints.filter((j) => !String(j).startsWith("hip_flex"));
  return rec;
}
function gateJointScores(assessment, rows) {
  if (!assessment || hipFlexScoredFor(assessment)) return rows;
  return rows.filter((r) => !String(r.joint_key ?? r.joint ?? "").startsWith("hip_flex") || r.score != null);
}

// app/src/lib/jointHistory.ts
function bodyScoreChange(earlier, later) {
  const before = mobilityRawScoreForAssessment(earlier);
  const now = mobilityRawScoreForAssessment(later);
  return { before, now, delta: now - before };
}
export {
  bodyScoreChange,
  gateAssessment,
  gateJointScores,
  mobilityRawScoreForAssessment,
  mobilityScoreForAssessment,
  setHipFlexScoredAtMs
};
