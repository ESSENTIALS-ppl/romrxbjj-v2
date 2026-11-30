// features-update-email (Nov 30 2026). BUILD ONLY: not deployed, nothing sent. Deploy by name with verify_jwt false (cron-secret auth, like lifecycle-emails).
// Caller: public.features_update_call(p_send) from migration 20261130200000 (vault cron secret). Dry run unless every gate in handler.ts passes.
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";
import { handle } from "./handler.ts";
import { deletionRequested } from "./deletion.ts";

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

Deno.serve((req) => handle(req, {
  env: (k) => Deno.env.get(k),
  cronOk,
  load: async () => {
    const { data, error } = await sb.rpc("features_update_recipients");
    if (error) throw new Error("recipients load failed");
    return (data ?? []) as never;
  },
  isTest: async (email) => {
    try {
      const { data, error } = await sb.rpc("is_test_account", { p_email: email });
      return error ? true : data === true;
    } catch { return true; }
  },
  deletionRequested: (userId) => deletionRequested(sb, userId),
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
  sleep: (ms) => new Promise((r) => setTimeout(r, ms)),
}));
