// unsubscribe apply step (2026-11-30, BUILD ONLY). Moved out of index.ts unchanged for the existing scopes so it can be unit tested;
// adds "updates" (shared contract _shared/updates_optout.ts): sets ONLY users.updates_opt_out = true (migration 20261130_updates_opt_out, applied only after Jim's yes).
// "all" still sets users.marketing_opt_out and turns off the three reminder toggles; every other scope turns off one toggle.
import { SCOPE_SETTING, type UnsubScope } from "../_shared/unsub_token.ts";
import { UPDATES_OPT_OUT_COLUMN, UPDATES_SCOPE } from "../_shared/updates_optout.ts";
import { SCOPE_COLUMN } from "./token_path.ts";

// deno-lint-ignore no-explicit-any
type Admin = any;

/** Applies the opt-out for one verified token. Returns rows touched (server log only). Throws on a write error (caller answers 503). */
export async function applyOptOut(a: Admin, userId: string, scope: UnsubScope): Promise<number> {
  let n = 0;
  if (scope === "all") {
    const u = await a.from("users").update({ marketing_opt_out: true }).eq("id", userId).select("id");
    if (u.error) throw new Error("users update failed");
    n += u.data?.length ?? 0;
    const p = await a.from("notification_preferences")
      .update({ retest_reminders: false, email_reminders: false, weekly_digest: false }).eq("user_id", userId).select("id");
    if (p.error) throw new Error("preferences update failed");
    n += p.data?.length ?? 0;
  } else if (scope === UPDATES_SCOPE) {
    const u = await a.from("users").update({ [UPDATES_OPT_OUT_COLUMN]: true }).eq("id", userId).select("id");
    if (u.error) throw new Error("users update failed");
    n += u.data?.length ?? 0;
  } else {
    const p = await a.from("notification_preferences").update({ [SCOPE_COLUMN[SCOPE_SETTING[scope]]]: false }).eq("user_id", userId).select("id");
    if (p.error) throw new Error("preferences update failed");
    n += p.data?.length ?? 0;
  }
  return n;
}
