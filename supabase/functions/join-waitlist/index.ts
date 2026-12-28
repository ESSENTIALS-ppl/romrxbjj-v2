// join-waitlist (Supabase Edge Function, Deno). Deploy with verify_jwt = false.
// Jim order 2026-10-28 7:34 PM ET: the romrxbjj.com and romrxbodybuilding.com waitlist forms need a real backend.
// Writes public.sport_pack_waitlist (service role only), sends ONE transactional confirmation (Stacy-cleared copy),
// and serves the signed unsubscribe link. Sends nothing else.
//
// POST  application/json {name, email, site:'bjj'|'bb', role:'coach'|'trainer'|'gym'|'school', consent:true, hp_website?}
//       -> 200 {ok:true} for new AND duplicate. Errors: {ok:false,error}.
// GET   ?u=<token>  -> unsubscribes (text/plain page). Supabase rewrites text/html to text/plain on the default domain.
// POST  ?u=<token>  -> unsubscribes (RFC 8058 one-click from mail clients).
import { createClient } from "npm:@supabase/supabase-js@2";

const env = (k: string) => Deno.env.get(k) ?? "";

// ---- Stacy-cleared copy (evidence STACY-WAITLIST-COPY-20261028-1935.md, sha 2da991c2). Exact text, do not edit without Stacy. ----
export const CONSENT_TEXT_VERSION = "stacy-20261028-1935";
export const CONSENT_LINE =
  "We'll email you once to confirm, and again when coach tools open. Unsubscribe anytime. See our Privacy Policy.";
const EMAIL_SUBJECT = "You're on the ROMRx waitlist";
const REPLY_TO = "hello@romrx.io"; // a mailbox someone reads
// Live privacy policy: both sites' footers link to romrx.io/legal; /privacy is 404 on both sites.
const PRIVACY_URL = "https://romrx.io/legal#privacy";
const EMAIL_L1 = "Thanks for signing up. We'll email you when coach tools open.";
const EMAIL_L2 = "If you didn't sign up, ignore this email and we won't contact you again.";
const EMAIL_L3_PREFIX = "ROMRx, Dublin, Ohio. ";

const SITES = {
  bjj: { host: "romrxbjj.com", from: "ROMRx <jim@romrxbjj.com>" },
  bb: { host: "romrxbodybuilding.com", from: "ROMRx <jim@romrxbodybuilding.com>" },
  // Yoga staged 2026-12-27 (NOT deployed). No romrxyoga.com sender is set up, so yoga mail comes from the ROMRx HQ sender.
  // Needs staged SQL 02 (sport_pack_waitlist_site_chk must allow 'yoga') before this can store a yoga row.
  yoga: { host: "romrxyoga.com", from: "ROMRx <hello@romrx.io>" },
} as const;
type Site = keyof typeof SITES;
const ROLES = ["coach", "trainer", "gym", "school"] as const;

const ALLOWED_ORIGINS = new Set([
  "https://romrxbjj.com", "https://www.romrxbjj.com",
  "https://romrxbodybuilding.com", "https://www.romrxbodybuilding.com",
  "https://romrxyoga.com", "https://www.romrxyoga.com",
]);
const HONEYPOT = "hp_website";
const MAX_BODY = 4096;
const IP_LIMIT = 10, IP_WINDOW_MS = 3_600_000;       // per IP hash per hour
const EMAIL_LIMIT = 3, EMAIL_WINDOW_MS = 3_600_000;  // per email hash per hour
const RESEND_URL = () => env("RESEND_API_URL") || "https://api.resend.com/emails";

const enc = new TextEncoder();
const hex = (b: ArrayBuffer) => [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");
const sha256hex = async (s: string) => hex(await crypto.subtle.digest("SHA-256", enc.encode(s)));
const b64u = (b: ArrayBuffer | Uint8Array) =>
  btoa(String.fromCharCode(...new Uint8Array(b as ArrayBuffer))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const unb64u = (s: string) => Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));

async function hmacKey(): Promise<CryptoKey> {
  return crypto.subtle.importKey("raw", enc.encode(env("WAITLIST_UNSUB_SECRET")), { name: "HMAC", hash: "SHA-256" }, false, ["sign", "verify"]);
}
export async function makeToken(id: number): Promise<string> {
  const idPart = b64u(enc.encode(String(id)));
  const sig = await crypto.subtle.sign("HMAC", await hmacKey(), enc.encode("unsub:" + idPart));
  return `${idPart}.${b64u(sig)}`;
}
export async function readToken(tok: string): Promise<number | null> {
  const [idPart, sigPart] = tok.split(".");
  if (!idPart || !sigPart || tok.length > 200) return null;
  try {
    const ok = await crypto.subtle.verify("HMAC", await hmacKey(), unb64u(sigPart), enc.encode("unsub:" + idPart));
    if (!ok) return null;
    const id = Number(new TextDecoder().decode(unb64u(idPart)));
    return Number.isSafeInteger(id) && id > 0 ? id : null;
  } catch { return null; }
}

function corsHeaders(origin: string | null): Record<string, string> {
  const h: Record<string, string> = {
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "content-type, authorization, apikey, x-client-info",
    "Access-Control-Max-Age": "86400",
    "Vary": "Origin",
  };
  if (origin && originAllowed(origin)) h["Access-Control-Allow-Origin"] = origin;
  return h;
}
function originAllowed(origin: string): boolean {
  if (ALLOWED_ORIGINS.has(origin)) return true;
  // localhost only when explicitly enabled (local tests). Never set in prod.
  return env("WAITLIST_ALLOW_LOCALHOST") === "1" && /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
}
function json(status: number, body: unknown, origin: string | null, extra: Record<string, string> = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders(origin), "Content-Type": "application/json", "Cache-Control": "no-store", ...extra },
  });
}
function text(status: number, body: string) {
  return new Response(body, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
}
const err = (status: number, error: string, origin: string | null, extra: Record<string, string> = {}) =>
  json(status, { ok: false, error }, origin, extra);

const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;
function cleanName(v: unknown): string | null {
  if (typeof v !== "string") return null;
  const s = v.replace(/[\u0000-\u001f\u007f]/g, " ").replace(/\s+/g, " ").trim();
  return s.length >= 1 && s.length <= 100 ? s : null;
}
function cleanEmail(v: unknown): string | null {
  if (typeof v !== "string") return null;
  const s = v.trim().toLowerCase();
  if (s.length > 254 || !EMAIL_RE.test(s) || s.includes("..")) return null;
  const [local, domain] = s.split("@");
  if (local.length > 64 || !domain.includes(".") || /[<>(),;:"\\]/.test(s)) return null;
  return s;
}
function clientIp(req: Request): string {
  return (req.headers.get("cf-connecting-ip") || req.headers.get("x-forwarded-for")?.split(",")[0] || "unknown").trim();
}

function admin() {
  return createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"), {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

async function overLimit(db: ReturnType<typeof admin>, key: string, limit: number, windowMs: number): Promise<boolean> {
  try {
    const { data, error } = await db.rpc("rate_limit_hit", { p_key: key, p_limit: limit, p_window_ms: windowMs });
    const row = data as { allowed?: boolean } | null;
    return !error && !!row && row.allowed === false;
  } catch { return false; } // fail-open, same as the other edge functions
}

function unsubUrl(token: string) {
  return `${env("WAITLIST_PUBLIC_FN_URL") || `${env("SUPABASE_URL")}/functions/v1/join-waitlist`}?u=${token}`;
}
const esc = (s: string) => s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c] as string));

export function buildEmail(site: Site, unsub: string) {
  const privacy = PRIVACY_URL;
  const textBody = [EMAIL_L1, EMAIL_L2, "", `${EMAIL_L3_PREFIX}Unsubscribe (${unsub}) | Privacy Policy (${privacy})`].join("\n");
  const html = `<div style="font-family:Arial,Helvetica,sans-serif;max-width:560px;margin:0 auto;padding:24px;color:#1a2e2e;font-size:15px;line-height:1.6;">
<p>${esc(EMAIL_L1)}</p>
<p>${esc(EMAIL_L2)}</p>
<p style="font-size:13px;color:#555;">${esc(EMAIL_L3_PREFIX)}<a href="${esc(unsub)}">Unsubscribe</a> | <a href="${esc(privacy)}">Privacy Policy</a></p>
</div>`;
  return { subject: EMAIL_SUBJECT, text: textBody, html, privacy };
}

async function sendConfirmation(site: Site, to: string, token: string): Promise<boolean> {
  const key = env("RESEND_API_KEY");
  if (!key) { console.error("[join-waitlist] RESEND_API_KEY missing"); return false; }
  const unsub = unsubUrl(token);
  const m = buildEmail(site, unsub);
  try {
    const ctl = new AbortController();
    const t = setTimeout(() => ctl.abort(), 8000);
    const res = await fetch(RESEND_URL(), {
      method: "POST",
      signal: ctl.signal,
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        from: env(`WAITLIST_FROM_${site.toUpperCase()}`) || SITES[site].from,
        reply_to: REPLY_TO,
        to: [to],
        subject: m.subject,
        text: m.text,
        html: m.html,
        headers: { "List-Unsubscribe": `<${unsub}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" },
      }),
    });
    clearTimeout(t);
    const out = await res.json().catch(() => ({}));
    if (!res.ok) { console.error("[join-waitlist] resend failed", { status: res.status, name: out?.name }); return false; }
    return true;
  } catch (e) {
    console.error("[join-waitlist] resend exception", { err: String((e as Error)?.name ?? e) });
    return false;
  }
}

async function handleUnsubscribe(req: Request, token: string): Promise<Response> {
  if (!env("WAITLIST_UNSUB_SECRET")) return text(500, "Unsubscribe is unavailable right now.");
  const id = await readToken(token);
  if (id === null) return text(400, "This unsubscribe link is not valid. To be removed, email privacy@romrx.io.");
  const db = admin();
  const { error } = await db.from("sport_pack_waitlist")
    .update({ unsubscribed_at: new Date().toISOString() })
    .eq("id", id).is("unsubscribed_at", null);
  if (error) { console.error("[join-waitlist] unsub failed", { code: error.code }); return text(500, "Something went wrong. Email privacy@romrx.io and we will remove you."); }
  return text(200, "You are unsubscribed from the ROMRx waitlist. We will not email you again about it.");
}

export async function handler(req: Request): Promise<Response> {
  const origin = req.headers.get("origin");
  const url = new URL(req.url);

  if (req.method === "OPTIONS") {
    if (origin && !originAllowed(origin)) return new Response(null, { status: 403 });
    return new Response(null, { status: 204, headers: corsHeaders(origin) });
  }

  const u = url.searchParams.get("u");
  if (u !== null && (req.method === "GET" || req.method === "POST")) return handleUnsubscribe(req, u);

  if (req.method !== "POST") return err(405, "method_not_allowed", origin, { Allow: "POST, OPTIONS" });
  if (origin && !originAllowed(origin)) return err(403, "origin_not_allowed", null);
  if (!(req.headers.get("content-type") ?? "").toLowerCase().startsWith("application/json")) return err(415, "unsupported_media_type", origin);
  if (!env("WAITLIST_UNSUB_SECRET") || !env("SUPABASE_URL") || !env("SUPABASE_SERVICE_ROLE_KEY")) {
    console.error("[join-waitlist] missing config");
    return err(500, "server_error", origin); // fail closed: never store a sign-up we cannot unsubscribe
  }

  const raw = await req.text();
  if (raw.length > MAX_BODY) return err(413, "payload_too_large", origin);
  let body: Record<string, unknown>;
  try { body = JSON.parse(raw); if (!body || typeof body !== "object" || Array.isArray(body)) throw 0; }
  catch { return err(400, "invalid_json", origin); }

  // Honeypot: bots fill it. Pretend success, store nothing, send nothing.
  if (typeof body[HONEYPOT] === "string" && (body[HONEYPOT] as string).trim() !== "") return json(200, { ok: true }, origin);

  const name = cleanName(body.name);
  if (!name) return err(400, "invalid_name", origin);
  const email = cleanEmail(body.email);
  if (!email) return err(400, "invalid_email", origin);
  const site = body.site as Site;
  if (site !== "bjj" && site !== "bb" && site !== "yoga") return err(400, "invalid_site", origin);
  const role = body.role as typeof ROLES[number];
  if (!ROLES.includes(role)) return err(400, "invalid_role", origin);
  if (body.consent !== true) return err(400, "consent_required", origin);

  const db = admin();
  const ipHash = (await sha256hex("wl-ip:" + clientIp(req))).slice(0, 24);
  const emailHash = (await sha256hex("wl-em:" + email)).slice(0, 24);
  if (await overLimit(db, `join-waitlist:ip:${ipHash}`, IP_LIMIT, IP_WINDOW_MS) ||
      await overLimit(db, `join-waitlist:em:${emailHash}`, EMAIL_LIMIT, EMAIL_WINDOW_MS)) {
    return err(429, "too_many_requests", origin, { "Retry-After": "3600" });
  }

  const nowIso = new Date().toISOString();
  const consentSha = await sha256hex(CONSENT_LINE);
  const { data: ins, error: insErr } = await db.from("sport_pack_waitlist").insert({
    email, sport: `${site}:${role}`, site, role, name,
    source: SITES[site].host,
    consent_at: nowIso, consent_text_version: CONSENT_TEXT_VERSION, consent_text_sha256: consentSha,
  }).select("id").single();

  if (insErr) {
    if (insErr.code === "23505") {
      // Already on the list: identical 200, no email. If they had unsubscribed, a fresh sign-up with consent re-subscribes (still no email).
      const { error: reErr } = await db.from("sport_pack_waitlist")
        .update({ unsubscribed_at: null, consent_at: nowIso, consent_text_version: CONSENT_TEXT_VERSION, consent_text_sha256: consentSha })
        .eq("site", site).eq("role", role).eq("email", email).not("unsubscribed_at", "is", null);
      if (reErr) console.error("[join-waitlist] resub failed", { code: reErr.code });
      return json(200, { ok: true }, origin);
    }
    console.error("[join-waitlist] insert failed", { code: insErr.code });
    return err(500, "server_error", origin);
  }

  // New row: send the one confirmation. A failed send never fails the sign-up (the row is saved).
  const sent = await sendConfirmation(site, email, await makeToken(ins.id as number));
  if (sent) {
    const { error: upErr } = await db.from("sport_pack_waitlist").update({ confirmation_sent_at: new Date().toISOString() }).eq("id", ins.id);
    if (upErr) console.error("[join-waitlist] mark sent failed", { code: upErr.code });
  }
  return json(200, { ok: true }, origin);
}

// Importing this module for tests must not start a server.
if (import.meta.main) Deno.serve(handler);
