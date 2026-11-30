// features-update-email handler (Nov 30 2026). BUILD ONLY, not deployed, nothing sent.
// One-off send of the features update email to real users. All I/O is injected so every rule is testable.
// DEFAULT IS DRY RUN. A real send needs ALL of: FEATURES_UPDATE_SEND exactly "on", POST body {"send":"features_update_20261130"},
// no ?dry_run=1, COPY_READY true (Jim's approved text), a signing secret, and at most MAX_RECIPIENTS eligible people.
// Dry run returns counts only (no addresses, no ids).
import { COPY_READY, ROMRX_SENDER, buildEmail, isVariant, type Variant } from "./email.ts";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { mintUpdatesToken, updatesBlocked, updatesLinks, UPDATES_SCOPE } from "../_shared/updates_optout.ts";

export const EMAIL_ID = "features_update_20261130";
export const SEND_CONFIRM = EMAIL_ID;
/** Shared contract (_shared/updates_optout.ts): "updates" needs migration 20261130_updates_opt_out + the unsubscribe "updates" scope live. */
export const UNSUB_SCOPE = UPDATES_SCOPE;
export const MAX_RECIPIENTS = 100;
export const SEND_GAP_MS = 600; // stay under Resend's default 2 requests per second
/** Known test or fixture accounts, matched by id prefix (also excluded by the SQL filter). */
export const TEST_ID_PREFIXES = ["7c71e421", "076ce453", "ebfe4f3d"] as const;
/** Accounts with no test flag on the row, excluded by full id; also in the SQL filter. First: smoke-test account (Grant 4:19 PM ET).
 *  Then: the four Sep 21 bulk-import rows, not real users (Jim 5:07 PM ET via Grant). */
export const EXCLUDED_USER_IDS = [
  "e60cdb1c-c0e2-4e0d-809e-adcafe6facfd",
  "48a9640d-bb65-4043-9001-291c5bcf728f",
  "d637d856-98ec-428a-a167-08bcdabfcf48",
  "79c4cf6a-d09e-4803-8c8f-694859f8e27d",
  "569ac141-cd8a-4bb8-a422-5aa148439928",
] as const;

export interface Recipient { user_id: string; email: string | null; full_name: string | null; marketing_opt_out: boolean | null; updates_opt_out: boolean | null;
  /** U1 legacy free, U2 Base with a card, U3 never unlocked Base (SQL); anything else is skipped (no_variant). */
  variant: string | null; }
export type Skip = "no_email" | "marketing_opt_out" | "updates_opt_out" | "test_account" | "deletion_requested" | "no_variant" | "variant_off";
/** U3 (never unlocked Base) is CANCELLED (Jim 5:08 PM ET via Grant): it goes to no one, even if accounts match later.
 *  The SQL no longer returns U3 either; this guard holds even if it did. */
export const VARIANTS_OFF: readonly string[] = ["U3"];
export const variantOff = (v: string | null | undefined) => typeof v === "string" && VARIANTS_OFF.includes(v);

export interface Deps {
  env: (k: string) => string | undefined;
  cronOk: (req: Request) => Promise<boolean>;
  /** public.features_update_recipients() (the SQL eligibility filter). */
  load: () => Promise<Recipient[]>;
  /** public.is_test_account(email); true on any error (fail closed). */
  isTest: (email: string) => Promise<boolean>;
  /** Pending deletion request; true on any error (fail closed). */
  deletionRequested: (userId: string) => Promise<boolean>;
  /** true = this run owns the send; false = already sent (23505). Throws on a real error. */
  claim: (userId: string, emailId: string) => Promise<boolean>;
  release: (userId: string, emailId: string) => Promise<void>;
  send: (p: { from: string; replyTo: string; to: string; subject: string; html: string; text: string; headers: Record<string, string> }) => Promise<boolean>;
  sleep: (ms: number) => Promise<void>;
  /** TESTS ONLY. Production (index.ts) never passes it, so the real COPY_READY constant decides. */
  copyReadyForTest?: boolean;
}

export const flagOn = (v: string | null | undefined) => v === "on";
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/** Second line of defence in code, on top of the SQL filter. Order matters only for the reported reason. */
export async function screen(r: Recipient, d: Pick<Deps, "isTest" | "deletionRequested">): Promise<Skip | null> {
  const email = (r.email ?? "").trim();
  if (!email || !EMAIL_RE.test(email)) return "no_email";
  if (updatesBlocked(r)) return r.marketing_opt_out === true ? "marketing_opt_out" : "updates_opt_out";
  if (TEST_ID_PREFIXES.some((p) => r.user_id.toLowerCase().startsWith(p))) return "test_account";
  if ((EXCLUDED_USER_IDS as readonly string[]).includes(r.user_id.toLowerCase())) return "test_account";
  if (await d.isTest(email)) return "test_account";
  if (await d.deletionRequested(r.user_id)) return "deletion_requested";
  if (variantOff(r.variant)) return "variant_off";
  if (!isVariant(r.variant)) return "no_variant";
  return null;
}

export async function handle(req: Request, d: Deps): Promise<Response> {
  const json = (b: unknown, status = 200) => new Response(JSON.stringify(b), { status, headers: { "Content-Type": "application/json", "Cache-Control": "no-store" } });
  if (!(await d.cronOk(req))) return new Response("forbidden", { status: 403 });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  let body: Record<string, unknown> = {};
  try { const t = await req.text(); body = t ? JSON.parse(t) : {}; } catch { body = {}; }
  const url = new URL(req.url);
  const flag = flagOn(d.env("FEATURES_UPDATE_SEND"));
  const asked = body?.send === SEND_CONFIRM;
  const dryParam = url.searchParams.get("dry_run") === "1";
  const secret = d.env("UNSUBSCRIBE_HMAC_SECRET");

  const loaded = await d.load();
  const eligible: Recipient[] = [];
  const skipped: Record<string, number> = {};
  for (const r of loaded) {
    const s = await screen(r, d);
    if (s) skipped[s] = (skipped[s] ?? 0) + 1; else eligible.push(r);
  }
  const blockers: string[] = [];
  if (!flag) blockers.push("send_flag_off");
  if (!asked) blockers.push("no_send_body");
  if (dryParam) blockers.push("dry_run_param");
  if (!(d.copyReadyForTest ?? COPY_READY)) blockers.push("copy_not_ready");
  if (!secret || secret.length < 32) blockers.push("no_signing_secret");
  if (eligible.length > MAX_RECIPIENTS) blockers.push("over_max_recipients");
  const by_variant: Record<string, number> = {};
  for (const r of eligible) by_variant[r.variant!] = (by_variant[r.variant!] ?? 0) + 1;
  const summary = { email_id: EMAIL_ID, unsub_scope: UNSUB_SCOPE, loaded: loaded.length, eligible: eligible.length, by_variant, skipped };
  if (blockers.length) return json({ success: true, dry_run: true, blockers, ...summary });

  const res = { sent: 0, already: 0, failed: 0 };
  for (const r of eligible) {
    if (variantOff(r.variant)) { res.failed++; continue; } // second guard: an off variant never builds or sends
    const token = await mintUpdatesToken(secret, r.user_id);
    if (!token) { res.failed++; continue; } // fail closed: no opt-out link, no email
    const built = buildEmail(r.variant as Variant, r.full_name, updatesLinks(token), POSTAL_LINE);
    try {
      if (!(await d.claim(r.user_id, EMAIL_ID))) { res.already++; continue; }
    } catch { res.failed++; continue; }
    let ok = false;
    try { ok = await d.send({ from: ROMRX_SENDER.from, replyTo: ROMRX_SENDER.replyTo, to: r.email!.trim(), subject: built.subject, html: built.html, text: built.text, headers: built.headers }); } catch { ok = false; }
    if (ok) res.sent++;
    else { res.failed++; try { await d.release(r.user_id, EMAIL_ID); } catch { /* a re-run retries */ } }
    await d.sleep(SEND_GAP_MS);
  }
  return json({ success: true, dry_run: false, ...summary, results: res });
}
