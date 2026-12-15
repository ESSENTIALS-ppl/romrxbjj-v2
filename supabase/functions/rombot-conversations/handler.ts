// rombot-conversations v1 (FG-06 recent chats, STAGED, not deployed). Owner-only list and load of the caller's ROMBot chats.
// One ROMBot per account (FG-38): chats are per user, not per site or sport, so Base, BJJ and BB all see the same list.
// Auth: bearer user JWT only. Reads use the CALLER's JWT client, so the live RLS policies ("Users see own conversations" /
// "Users see own messages": auth.uid() = user_id) apply, AND every query also filters user_id explicitly (belt and braces).
// Read-only: no insert, update or delete. No service role.
export const ALLOWED_ORIGINS = [
  "https://romrx.io", "https://www.romrx.io", "https://app.romrx.io",
  "https://romrxbjj.com", "https://www.romrxbjj.com",
  "https://romrxbodybuilding.com", "https://www.romrxbodybuilding.com",
];
export function corsFor(req: Request, allowlistOn: boolean): Record<string, string> {
  const base = { "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
  if (!allowlistOn) return { ...base, "Access-Control-Allow-Origin": "*" };
  const o = req.headers.get("Origin") ?? "";
  return ALLOWED_ORIGINS.includes(o) ? { ...base, "Access-Control-Allow-Origin": o, Vary: "Origin" } : { ...base, Vary: "Origin" };
}

export const flagOn = (v: string | undefined | null): boolean => v === "on"; // fail-safe: only exactly "on"
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
export const LIST_DEFAULT = 20, LIST_MAX = 50, MSG_DEFAULT = 100, MSG_MAX = 200;

// deno-lint-ignore no-explicit-any
type Db = any;
export interface Deps { userClient: (authHeader: string) => Db; allowlistOn: boolean }

function clamp(v: unknown, def: number, max: number): number {
  const n = Math.floor(Number(v));
  return Number.isFinite(n) && n > 0 ? Math.min(n, max) : def;
}

export async function handle(req: Request, deps: Deps): Promise<Response> {
  const cors = corsFor(req, deps.allowlistOn);
  const out = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
  if (req.method === "OPTIONS") return new Response(null, { headers: cors });
  if (req.method !== "POST") return out(405, { error: "POST only" });
  const authHeader = req.headers.get("Authorization") ?? "";
  if (!authHeader.toLowerCase().startsWith("bearer ")) return out(401, { error: "Unauthorized" });
  const db = deps.userClient(authHeader);
  const { data: { user } = { user: null }, error: aErr } = await db.auth.getUser();
  if (aErr || !user?.id) return out(401, { error: "Unauthorized" });
  let body: Record<string, unknown> = {};
  try { body = await req.json(); } catch { return out(400, { error: "Invalid JSON" }); }
  const action = String(body.action ?? "");

  if (action === "list") {
    const limit = clamp(body.limit, LIST_DEFAULT, LIST_MAX);
    let q = db.from("ai_conversations")
      .select("id, title, sport, message_count, created_at, updated_at")
      .eq("user_id", user.id);
    if (body.before) {
      const t = Date.parse(String(body.before));
      if (!Number.isFinite(t)) return out(400, { error: "before must be an ISO timestamp (a previous updated_at)" });
      q = q.lt("updated_at", new Date(t).toISOString());
    }
    const { data, error } = await q.order("updated_at", { ascending: false }).limit(limit + 1);
    if (error) return out(500, { error: "list_failed" });
    const rows = (data ?? []) as Record<string, unknown>[];
    const page = rows.slice(0, limit);
    return out(200, {
      conversations: page.map((r) => ({ id: r.id, title: r.title ?? null, sport: r.sport ?? null, message_count: r.message_count ?? 0, created_at: r.created_at, updated_at: r.updated_at })),
      next_before: rows.length > limit ? page[page.length - 1].updated_at : null,
    });
  }

  if (action === "get") {
    const id = String(body.conversation_id ?? "");
    if (!UUID.test(id)) return out(400, { error: "conversation_id required" });
    const { data: conv } = await db.from("ai_conversations").select("id, title, sport, message_count, created_at, updated_at").eq("id", id).eq("user_id", user.id).maybeSingle();
    if (!conv) return out(404, { error: "Conversation not found" }); // same answer for "does not exist" and "not yours"
    const limit = clamp(body.limit, MSG_DEFAULT, MSG_MAX);
    // newest N, returned oldest to newest (same tie-break as ai-chat: role asc on the newest-first read)
    const { data: msgs, error } = await db.from("ai_messages").select("id, role, content, created_at")
      .eq("conversation_id", id).eq("user_id", user.id)
      .order("created_at", { ascending: false }).order("role", { ascending: true }).limit(limit + 1);
    if (error) return out(500, { error: "load_failed" });
    const rows = (msgs ?? []) as Record<string, unknown>[];
    const hasMore = rows.length > limit;
    const page = rows.slice(0, limit).reverse();
    return out(200, { conversation: conv, messages: page, has_more_older: hasMore });
  }
  return out(400, { error: "action must be list or get" });
}
