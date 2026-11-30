// updates_optout.ts (2026-11-30, BUILD ONLY). SHARED CONTRACT for "updates only" unsubscribes, used by every product-update sender
// (features-update-email now; the reminder catch-up emails next) and by the unsubscribe function.
// Contract (Grant via Avery's parent, Nov 30 3:10 PM ET):
//  - token scope "updates"; column updates_opt_out boolean not null default false (migration 20261130_updates_opt_out, NOT applied).
//  - An "updates" opt-out sets ONLY updates_opt_out. It never touches marketing_opt_out or the reminder toggles.
//  - Senders skip anyone with updates_opt_out OR marketing_opt_out true.
// Storage: public.profiles is a VIEW over public.users (security_invoker). A view cannot hold a column, so the column lives on
// public.users and the migration re-creates public.profiles with updates_opt_out appended. Writes go to public.users (service role).
// Canonical copy is supabase/functions/_shared/. Each function bundles a byte-identical copy in its own _shared/ (deploy by name);
// _shared/updates_optout.test.ts fails if any copy drifts.
import { signUnsubToken } from "./unsub_token.ts";

export const UPDATES_SCOPE = "updates" as const;
export const UPDATES_OPT_OUT_COLUMN = "updates_opt_out" as const;
/** Physical table the column lives on (public.profiles view exposes it read side). */
export const UPDATES_OPT_OUT_TABLE = "users" as const;
export const UNSUB_FUNCTION_URL = "https://cqzvqzwwevnflinxgnpp.supabase.co/functions/v1/unsubscribe";
export const BASE_CONFIRM_PAGE = "https://romrx.io/app/unsubscribe";

/** Mints the per-person signed "updates" token at send time (HMAC-SHA256, same as lifecycle-emails). null = no secret or bad id: do not send. */
export function mintUpdatesToken(secret: string | null | undefined, userId: string): Promise<string | null> {
  return signUnsubToken(secret, userId, UPDATES_SCOPE);
}

/** Footer link (romrx.io confirm page) and RFC 8058 one-click header URL for an "updates" token. */
export function updatesLinks(token: string): { off: string; oneClick: string; headers: Record<string, string> } {
  const oneClick = `${UNSUB_FUNCTION_URL}?t=${token}&b=base`;
  return {
    off: `${BASE_CONFIRM_PAGE}?t=${token}`,
    oneClick,
    headers: { "List-Unsubscribe": `<${oneClick}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" },
  };
}

/** Sender-side skip rule: true = do not send a product update email. */
export function updatesBlocked(row: { marketing_opt_out?: boolean | null; updates_opt_out?: boolean | null }): boolean {
  return row.marketing_opt_out === true || row.updates_opt_out === true;
}
