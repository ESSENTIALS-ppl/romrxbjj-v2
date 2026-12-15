// compute-tiers-base - NEW BASE-ROM MODEL (ISOLATED TEST FUNCTION)
// ==================================================================
// Model (Jim 2026-07-06): ONE assessment per user = the ROMRx Base ROM.
// Every +sport app the user buys (BJJ, Bodybuilding, both) reads from that
// SAME Base ROM. There is NO sport-specific assessment. So this function
// scores the technique catalogs for ALL sports off the single Base assessment.
//
// *** This is a STANDALONE function for isolated testing. ***
// *** It is NOT wired to any trigger. The live `compute-tiers` function and its
//     AFTER INSERT trigger are UNTOUCHED. Current/real users are unaffected
//     until Jim explicitly promotes this model. ***
//
// Scoring math (classify / worst-joint R/Y/G) is identical to live compute-tiers
// v34; only the technique-catalog selection changed (all sports, not one).

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const JOINT_TARGETS: Record<string, number> = {
  hip_er_l: 45, hip_er_r: 45,
  hip_ir_l: 45, hip_ir_r: 45,
  hip_abd_l: 90, hip_abd_r: 90,
  hip_flex_l: 120, hip_flex_r: 120,
  hip_ext_l: 30, hip_ext_r: 30,
  shoulder_er_l: 90, shoulder_er_r: 90,
  shoulder_flex_l: 180, shoulder_flex_r: 180,
  ankle_df_l: 20, ankle_df_r: 20,
  cervical_rot_l: 80, cervical_rot_r: 80,
  cervical_lat_l: 45, cervical_lat_r: 45,
  cervical_flex: 50, cervical_ext: 60,
  thoracic_rot_l: 45, thoracic_rot_r: 45,
  lumbar_flex: 60, lumbar_ext: 25,
  balance_l: 30, balance_r: 30,
};

const YELLOW_BAND = 0.90;

const BILATERAL: Record<string, [string, string]> = {
  hip_er:        ["hip_er_l", "hip_er_r"],
  hip_ir:        ["hip_ir_l", "hip_ir_r"],
  hip_abd:       ["hip_abd_l", "hip_abd_r"],
  hip_flex:      ["hip_flex_l", "hip_flex_r"],
  shoulder_er:   ["shoulder_er_l", "shoulder_er_r"],
  shoulder_flex: ["shoulder_flex_l", "shoulder_flex_r"],
  ankle_df:      ["ankle_df_l", "ankle_df_r"],
  cervical_rot:  ["cervical_rot_l", "cervical_rot_r"],
  cervical_lat:  ["cervical_lat_l", "cervical_lat_r"],
};
const SINGLE: Record<string, string> = {
  lumbar_flex:   "lumbar_flex",
  lumbar_ext:    "lumbar_ext",
  cervical_flex: "cervical_flex",
  cervical_ext:  "cervical_ext",
};
const EVALUABLE = new Set([...Object.keys(BILATERAL), ...Object.keys(SINGLE)]);

function toNum(v: unknown): number | null {
  if (v == null) return null;
  const n = typeof v === "number" ? v : Number(v);
  return isFinite(n) ? n : null;
}

function athleteValue(a: Record<string, unknown>, joint: string): number | null {
  if (joint in BILATERAL) {
    const [l, r] = BILATERAL[joint];
    const vs = [toNum(a[l]), toNum(a[r])].filter((x): x is number => x != null);
    return vs.length ? Math.min(...vs) : null;
  }
  if (joint in SINGLE) return toNum(a[SINGLE[joint]]);
  return null;
}

type LimitingJoint = { joint: string; value: number | null; min: number; ratio?: number; reason?: string };
type TierResult = { tier: "GREEN" | "YELLOW" | "RED"; limiting: LimitingJoint[] };

function classify(a: Record<string, unknown>, technique: Record<string, unknown>): TierResult {
  const required: { joint: string; thresh: number }[] = [];
  for (const [col, val] of Object.entries(technique)) {
    if (!col.endsWith("_min")) continue;
    const thresh = toNum(val);
    if (thresh == null || thresh === 0) continue;
    const joint = col.slice(0, -4);
    if (!EVALUABLE.has(joint)) continue;
    required.push({ joint, thresh });
  }
  if (required.length === 0) return { tier: "GREEN", limiting: [] };

  const limiting: LimitingJoint[] = [];
  const missing: LimitingJoint[] = [];
  let worstRatio: number | null = null;

  for (const { joint, thresh } of required) {
    const av = athleteValue(a, joint);
    if (av == null) {
      missing.push({ joint, value: null, min: thresh, reason: "not_measured" });
      continue;
    }
    const ratio = thresh ? av / thresh : 1.0;
    if (worstRatio == null || ratio < worstRatio) worstRatio = ratio;
    if (ratio < 1.0) limiting.push({ joint, value: av, min: thresh, ratio: Math.round(ratio * 1000) / 1000 });
  }

  if (worstRatio != null && worstRatio < YELLOW_BAND) {
    return { tier: "RED", limiting: limiting.filter(x => (x.ratio ?? 1) < YELLOW_BAND) };
  }
  const band = limiting.filter(x => (x.ratio ?? 1) >= YELLOW_BAND && (x.ratio ?? 1) < 1.0);
  if (band.length || missing.length) {
    return { tier: "YELLOW", limiting: [...band, ...missing] };
  }
  return { tier: "GREEN", limiting: [] };
}

function computeWorstJointKeys(a: Record<string, unknown>, limit = 5): string[] {
  const rows: { key: string; pct: number }[] = [];
  for (const [key, target] of Object.entries(JOINT_TARGETS)) {
    const num = toNum(a[key]);
    if (num == null) continue;
    rows.push({ key, pct: Math.max(0, Math.min(1, num / target)) });
  }
  rows.sort((x, y) => x.pct - y.pct);
  return rows.slice(0, limit).map(r => r.key);
}

function computeRomTotal(a: Record<string, unknown>): number {
  const pcts: number[] = [];
  for (const [key, target] of Object.entries(JOINT_TARGETS)) {
    const num = toNum(a[key]);
    if (num == null) continue;
    pcts.push(Math.max(0, Math.min(1, num / target)) * 100);
  }
  if (pcts.length === 0) return 0;
  return Math.round(pcts.reduce((s, x) => s + x, 0) / pcts.length);
}

// Row 19 caller check. Two accepted callers: (1) the assessments DB trigger, which sends x-cron-secret (verified by
// public.verify_webhook_secret('cron_webhook_secret'), fail closed); (2) a signed-in user whose JWT owns the assessment.
// COMPUTE_TIERS_ENFORCE: unset/"off" = log-only (warn, still process); "on" = reject with 401. Flip with an env change, no redeploy.
// deno-lint-ignore no-explicit-any
async function callerOk(req: Request, supa: any, assessmentUserId: string | null): Promise<boolean> {
  const url = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const got = (req.headers.get("x-cron-secret") ?? "").trim();
  if (got.length >= 32) {
    try {
      const r = await fetch(`${url}/rest/v1/rpc/verify_webhook_secret`, {
        method: "POST",
        headers: { apikey: key, Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
        body: JSON.stringify({ p_name: "cron_webhook_secret", p_candidate: got }),
      });
      if (r.ok && (await r.json()) === true) return true;
    } catch { /* fall through */ }
  }
  const auth = req.headers.get("authorization") ?? "";
  const token = auth.toLowerCase().startsWith("bearer ") ? auth.slice(7).trim() : "";
  if (token && assessmentUserId) {
    try {
      const { data } = await supa.auth.getUser(token);
      if (data?.user?.id && data.user.id === assessmentUserId) return true;
    } catch { /* fall through */ }
  }
  return false;
}
function enforceOn(): boolean { return (Deno.env.get("COMPUTE_TIERS_ENFORCE") ?? "").toLowerCase() === "on"; }

Deno.serve(async (req: Request) => {
  try {
    const body = await req.json().catch(() => ({}));
    const record = (body?.record ?? body) as Record<string, unknown>;
    const assessmentId = record?.id as string | undefined;

    if (!assessmentId) {
      return json({ success: false, error: "missing_assessment_id" }, 400);
    }

    const supa = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    );

    const { data: assessment, error: fetchErr } = await supa
      .from("assessments")
      .select("*")
      .eq("id", assessmentId)
      .single();
    if (fetchErr || !assessment) {
      return json({ success: false, error: "assessment_not_found", detail: fetchErr?.message }, 404);
    }
    if (!(await callerOk(req, supa, (assessment.user_id as string | null) ?? null))) {
      console.warn("compute-tiers: caller check failed", { enforce: enforceOn() });
      if (enforceOn()) return json({ success: false, error: "unauthorized" }, 401);
    }

    const sport = (assessment.sport as string | undefined) ?? "general";
    const userId = assessment.user_id as string | undefined;
    const athleteId = (assessment.athlete_id as string | undefined) ?? null;

    const worstJoints = computeWorstJointKeys(assessment, 5);
    const romTotal = computeRomTotal(assessment);
    const { error: updErr } = await supa
      .from("assessments")
      .update({ worst_joints: worstJoints, rom_total: romTotal })
      .eq("id", assessmentId);
    if (updErr) {
      return json({ success: false, error: "assessment_update_failed", detail: updErr.message }, 500);
    }

    // === NEW BASE-ROM MODEL: one Base assessment scores ALL sport catalogs ===
    const SCORED_SPORTS = ["bjj", "bodybuilding"];

    const { data: techniques, error: techErr } = await supa
      .from("techniques")
      .select("*")
      .in("sport", SCORED_SPORTS);
    if (techErr || !techniques) {
      return json({ success: false, error: "techniques_fetch_failed", detail: techErr?.message }, 500);
    }

    const now = new Date().toISOString();
    const rows: Record<string, unknown>[] = [];
    const perSport: Record<string, Record<string, number>> = {};
    for (const s of SCORED_SPORTS) perSport[s] = { GREEN: 0, YELLOW: 0, RED: 0 };

    for (const t of techniques as Record<string, unknown>[]) {
      const catalogSport = (t.sport as string) ?? "unknown";
      const res = classify(assessment, t);
      if (perSport[catalogSport]) perSport[catalogSport][res.tier]++;
      rows.push({
        user_id: userId,
        athlete_id: athleteId,
        assessment_id: assessmentId,
        technique_id: t.id,
        technique_code: t.code,
        sport: catalogSport,
        tier: res.tier,
        limiting_joints: res.limiting.map(l =>
          l.reason === "not_measured"
            ? `${l.joint}:not_measured(min ${l.min})`
            : `${l.joint}:${l.value} vs min ${l.min}`
        ),
        computed_at: now,
      });
    }

    if (rows.length) {
      const { error: upErr } = await supa
        .from("technique_eligibility")
        .upsert(rows, { onConflict: "user_id,assessment_id,technique_id" });
      if (upErr) {
        return json({ success: false, error: "eligibility_upsert_failed", detail: upErr.message }, 500);
      }
    }

    return json({
      success: true,
      model: "base-rom-all-sports",
      assessment_id: assessmentId,
      base_assessment_sport: sport,
      worst_joints: worstJoints,
      rom_total: romTotal,
      eligibility: { written: rows.length, per_sport: perSport },
    });
  } catch (e) {
    return json({ success: false, error: "unexpected", detail: String(e) }, 500);
  }
});

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
