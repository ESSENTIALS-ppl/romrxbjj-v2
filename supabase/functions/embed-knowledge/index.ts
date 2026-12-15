// ============================================================
// ROMRx embed-knowledge — Supabase Edge Function
// Sprint 2: require x-romrx-cron-secret or Authorization Bearer matching ROMRX_CRON_SECRET/CRON_SECRET
// Auth v23: ALSO accept x-cron-secret equal to Vault cron_webhook_secret (what public.cron_call_edge sends),
//   checked by RPC public.verify_webhook_secret (secret never leaves the DB). Env-secret path unchanged.
// Embeds rombot_knowledge rows that lack an embedding
// Uses OpenAI text-embedding-ada-002 (1536-d; prior lock)
// Optional JSON body: { "sport": "general" } — only embed that sport's null rows
// ============================================================
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const OPENAI_KEY = Deno.env.get("romrx_openai_key") ?? "";

// Vault cron_webhook_secret caller check (same pattern as send-conversion-drip / send-renewal-reminders / send-whats-new).
// pg_cron/pg_net caller: public.cron_call_edge('embed-knowledge') sends header x-cron-secret = vault value.
// The value is compared inside Postgres (verify_webhook_secret, service_role only); the function never reads or logs it.
async function vaultCronOk(req: Request): Promise<boolean> {
  const got = (req.headers.get("x-cron-secret") ?? "").trim();
  if (got.length < 32) return false;
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/verify_webhook_secret`, {
      method: "POST",
      headers: { apikey: SUPABASE_SERVICE_KEY, Authorization: `Bearer ${SUPABASE_SERVICE_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ p_name: "cron_webhook_secret", p_candidate: got }),
    });
    return r.ok && (await r.json()) === true;
  } catch (_e) {
    return false;
  }
}

async function getEmbedding(text: string): Promise<number[] | null> {
  try {
    const res = await fetch("https://api.openai.com/v1/embeddings", {
      method: "POST",
      headers: { Authorization: `Bearer ${OPENAI_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ model: "text-embedding-ada-002", input: text.slice(0, 8000) }),
    });
    const data = await res.json();
    if (!res.ok) { console.error("OpenAI embeddings error:", data.error?.message); return null; }
    return data.data?.[0]?.embedding ?? null;
  } catch (err) { console.error("Embedding fetch error:", err); return null; }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-romrx-cron-secret" } });
  }

  const expected = Deno.env.get("ROMRX_CRON_SECRET") ?? Deno.env.get("CRON_SECRET") ?? "";
  const headerSecret = req.headers.get("x-romrx-cron-secret") ?? "";
  const auth = req.headers.get("authorization") ?? "";
  const bearer = auth.toLowerCase().startsWith("bearer ") ? auth.slice(7).trim() : "";
  const provided = headerSecret || bearer;
  const envOk = !!expected && !!provided && provided === expected;
  if (!envOk && !(await vaultCronOk(req))) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
    });
  }

  try {
    let sportFilter: string | null = null;
    if (req.method === "POST") {
      try {
        const body = await req.json();
        if (body && typeof body.sport === "string" && body.sport.trim()) {
          sportFilter = body.sport.trim().toLowerCase();
        }
      } catch { /* empty body OK */ }
    }

    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);
    let q = supabase.from("rombot_knowledge").select("id, topic, chunk").is("embedding", null);
    if (sportFilter) q = q.eq("sport", sportFilter);
    const { data: rows, error: fetchError } = await q;
    if (fetchError) throw new Error(`Failed to fetch rows: ${fetchError.message}`);
    if (!rows || rows.length === 0) {
      return new Response(JSON.stringify({ message: "No rows to embed", embedded: 0, sport: sportFilter }), { headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" } });
    }
    let embedded = 0, failed = 0;
    const errors: string[] = [];
    for (const row of rows) {
      const embedding = await getEmbedding(`${row.topic}: ${row.chunk}`);
      if (!embedding) { failed++; errors.push(`Row ${row.id}: embedding failed`); continue; }
      const { error: updateError } = await supabase.from("rombot_knowledge").update({ embedding }).eq("id", row.id);
      if (updateError) { failed++; errors.push(`Row ${row.id}: ${updateError.message}`); } else { embedded++; }
      await new Promise(r => setTimeout(r, 100));
    }
    return new Response(JSON.stringify({ message: "Embedding complete", total_rows: rows.length, embedded, failed, sport: sportFilter, errors: errors.length > 0 ? errors : undefined }), { headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" } });
  } catch (err) {
    const msg = err instanceof Error ? err.message : "Unknown error";
    return new Response(JSON.stringify({ error: msg }), { status: 500, headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" } });
  }
});
