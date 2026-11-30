// B + A (2026-11-30, BUILD ONLY): catch-up kinds retest_overdue / long_lapsed (source/catchup.ts) and scoped backfill markers (logic.ts BACKFILL).
// lifecycle-emails (from live v1) + P1-15 digest lines + P1-16 lapsed + P1-08 day 7 / day 14. Base From/Reply-To = ROMRX_SENDER (ROMRx <hello@romrx.io>, P1-08). No P1-02 audience rewrite. BRANCH ONLY: not deployed.
// Cron-only (x-cron-secret via public.verify_webhook_secret, fail closed). Dry run unless LIFECYCLE_EMAILS_SEND === "on".
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";
import { handle } from "./handler.ts";
import { explicitOn, type Candidate, type Kind } from "./logic.ts";
import { appScore, latestTwoFull } from "./score.ts";
import { deletionRequested } from "./deletion.ts";
import type { SendRow } from "./catchup.ts";
import { UPDATES_OPT_OUT_COLUMN, UPDATES_OPT_OUT_TABLE } from "../_shared/updates_optout.ts";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY") ?? "";
const sb = createClient(SUPABASE_URL, KEY);

async function cronOk(req: Request): Promise<boolean> {
  const got = (req.headers.get("x-cron-secret") ?? "").trim();
  if (got.length < 32) return false;
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/verify_webhook_secret`, {
      method: "POST",
      headers: { apikey: KEY, Authorization: `Bearer ${KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ p_name: "cron_webhook_secret", p_candidate: got }),
    });
    return r.ok && (await r.json()) === true;
  } catch { return false; }
}

const iso = (d: Date) => d.toISOString();
async function load(kinds: Kind[]): Promise<Candidate[]> {
  const toggleOf = (k: Kind) => (k === "protocol" || k === "lapsed") ? "email_reminders.eq.true" : k === "digest" ? "weekly_digest.eq.true" : "retest_reminders.eq.true";
  const toggles = [...new Set(kinds.map(toggleOf))].join(",");
  const PREF_COLS = "user_id, reminder_time, timezone, retest_reminders, email_reminders, weekly_digest, created_at, updated_at, retest_opt_in_at, protocol_opt_in_at, digest_opt_in_at";
  // A (BUILD ONLY): read the scoped backfill markers when migration 20261130210000 has added them. Before that, the same read
  // as v14 (the markers are then undefined and change nothing).
  const withBackfill = await sb.from("notification_preferences").select(`${PREF_COLS}, retest_backfill_at, lapsed_backfill_at`).or(toggles).limit(5000);
  const read = withBackfill.error ? await sb.from("notification_preferences").select(PREF_COLS).or(toggles).limit(5000) : withBackfill;
  const { error } = read;
  // deno-lint-ignore no-explicit-any
  const prefs = read.data as any[] | null;
  if (error) throw new Error("prefs load failed");
  // Only users with an EXPLICIT saved-on toggle for at least one requested kind are loaded further.
  const keep = (prefs ?? []).filter((p) => kinds.some((k) => explicitOn(p as never, k)));
  const out: Candidate[] = [];
  // Hip flexion cutover, read the way the apps read it. Missing or unreadable = null = everything treated as pre-cutover (same as the apps).
  let cutMs: number | null = null;
  try {
    const { data: cut } = await sb.from("scoring_cutovers").select("effective_at").eq("key", "hip_flex_scored").maybeSingle();
    const t = Date.parse(String((cut as Record<string, unknown> | null)?.effective_at ?? ""));
    cutMs = Number.isFinite(t) ? t : null;
  } catch { cutMs = null; }
  for (const p of keep) {
    const { data: u } = await sb.from("users").select("id, email, full_name, active_sport, marketing_opt_out, base_status").eq("id", p.user_id).maybeSingle();
    if (!u) continue;
    // B catch-up facts. Every read fails closed (null = the catch-ups skip this user; live kinds are unaffected).
    const cf = { base_status: (u as Record<string, unknown>).base_status as string | null ?? null, is_test: null as boolean | null, updates_opt_out: null as boolean | null, history: null as SendRow[] | null };
    if (kinds.includes("retest") || kinds.includes("lapsed")) {
      try {
        const { data: t, error: tErr } = await sb.rpc("is_test_account", { p_email: u.email });
        if (!tErr && typeof t === "boolean") cf.is_test = t;
      } catch { cf.is_test = null; }
      try { // users.updates_opt_out exists only after the shared migration 20261130_updates_opt_out. Missing column = unread.
        const { data: uo, error: uoErr } = await sb.from(UPDATES_OPT_OUT_TABLE).select(UPDATES_OPT_OUT_COLUMN).eq("id", p.user_id).maybeSingle();
        const v = uo ? (uo as Record<string, unknown>)[UPDATES_OPT_OUT_COLUMN] : undefined;
        if (!uoErr && typeof v === "boolean") cf.updates_opt_out = v;
      } catch { cf.updates_opt_out = null; }
      try {
        const { data: h, error: hErr } = await sb.from("email_sends").select("email_id, sent_at").eq("user_id", p.user_id)
          .or("email_id.like.lc-retest*,email_id.like.lc-lapsed-*,email_id.like.lc-longlapsed*,email_id.like.winback*,email_id.like.lc-winback*").limit(500);
        if (!hErr && Array.isArray(h)) cf.history = h.map((r) => ({ email_id: String(r.email_id), sent_at: String(r.sent_at) }));
      } catch { cf.history = null; }
    }
    // Newest two FULL assessments (quick re-checks skipped), ordered like My Body (assessed_at desc). Delta is newest vs the one immediately before it.
    const rows = await latestTwoFull(sb, p.user_id);
    const a = rows[0] ? { id: String(rows[0].id), assessed_at: String(rows[0].assessed_at) } : null;
    const latestScore = rows[0] ? appScore(rows[0], cutMs) : null;
    const previousScore = rows[1] ? appScore(rows[1], cutMs) : null;
    const { data: s } = await sb.from("protocol_sessions").select("session_date").eq("user_id", p.user_id).order("session_date", { ascending: false }).limit(90);
    const { count } = await sb.from("protocols").select("id", { count: "exact", head: true }).eq("user_id", p.user_id);
    let schedule: Candidate["schedule"] = null;
    try {
      const { data: sch, error: schErr } = await sb.from("user_mobility_schedule").select("last_assessment_id, last_assessed_at, next_retest_at, next_check_at").eq("user_id", p.user_id).maybeSingle();
      if (!schErr && sch) schedule = sch as Candidate["schedule"];
    } catch { schedule = null; } // table may not exist until the P1-07 030000 migration is applied; nextCheck omits the line
    let lastSignIn: string | null = null;
    try {
      const { data: au } = await sb.auth.admin.getUserById(p.user_id);
      lastSignIn = au?.user?.last_sign_in_at ?? null;
    } catch { lastSignIn = null; }
    // Lapsed fix: newest real app use. Indexed lookup (product_events_user_created_idx on user_id, created_at DESC), one row.
    // auth.sessions is not readable here (service_role has no SELECT on it), so web product_events stand in for session activity.
    let lastAppEvent: string | null = null;
    let activityReadFailed = false;
    try {
      const { data: ev, error: evErr } = await sb.from("product_events").select("created_at").eq("user_id", p.user_id).eq("source", "web").order("created_at", { ascending: false }).limit(1);
      if (evErr) activityReadFailed = true;
      else lastAppEvent = ev && ev.length ? String(ev[0].created_at) : null;
    } catch { activityReadFailed = true; }
    let hasQuick = false;
    try {
      const since = schedule?.last_assessed_at ?? a?.assessed_at; // quick rows after the last full assessment only
      if (since) {
        const { data: q, error: qErr } = await sb.from("assessments").select("id").eq("user_id", p.user_id).eq("check_kind", "quick").gt("assessed_at", since).limit(1);
        if (!qErr && q && q.length) hasQuick = true;
      }
    } catch { hasQuick = false; } // column may not exist until the P1-06 check_kind migration is applied
    out.push({
      user_id: p.user_id, email: u.email, full_name: u.full_name, active_sport: u.active_sport, marketing_opt_out: u.marketing_opt_out,
      deletion_requested: await deletionRequested(sb, p.user_id), pref: p as never, latest_assessment: a, latest_score: latestScore, previous_score: previousScore,
      session_dates: (s ?? []).map((r) => String(r.session_date)), has_protocol: (count ?? 0) > 0,
      schedule, last_sign_in_at: lastSignIn, last_app_event_at: lastAppEvent, activity_read_failed: activityReadFailed, has_quick_check: hasQuick,
      ...cf,
    } as Candidate);
  }
  return out;
}

Deno.serve((req) => handle(req, {
  env: (k) => Deno.env.get(k),
  cronOk, now: () => new Date(), load,
  claim: async (user_id, email_id) => {
    const { error } = await sb.from("email_sends").insert({ user_id, email_id });
    if (!error) return true;
    if (error.code === "23505") return false;
    throw new Error("claim failed");
  },
  release: async (user_id, email_id) => { await sb.from("email_sends").delete().eq("user_id", user_id).eq("email_id", email_id); },
  send: async (p) => {
    if (!RESEND_API_KEY) return false;
    const r = await fetch("https://api.resend.com/emails", {
      method: "POST", headers: { Authorization: `Bearer ${RESEND_API_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ from: p.from, to: [p.to], subject: p.subject, html: p.html, text: p.text, reply_to: p.replyTo, headers: p.headers }),
    });
    return r.ok;
  },
}));
