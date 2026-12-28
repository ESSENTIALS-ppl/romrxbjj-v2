-- STAGED ONLY. NOT APPLIED. Needs Jim's explicit go-ahead before any apply.
-- Apply path if approved: Supabase MCP apply_migration only (never CLI db push).
-- Project: cqzvqzwwevnflinxgnpp (romrxbjj-v2)
-- Purpose: when a sport pack (+BJJ or +Bodybuilding) becomes active on sport_entitlements,
-- backfill technique_eligibility from the user's latest full Base assessment.
--
-- Root cause this fixes:
--   recompute_user_eligibility(p_user_id) only scores sports listed in users.sports_enabled.
--   stripe-webhook calls add_sport_access(), which adds the sport to users.sports_enabled
--   and then calls recompute_user_eligibility(). A manual or QA grant that inserts
--   sport_entitlements directly does neither, so the pack stays at 0 rows until a new
--   assessment (or a belt change, which calls compute-tiers) runs the recompute.
--   The only trigger on sport_entitlements today (zz_pe_sport_entitlement) just logs an event.
--
-- Design notes:
--   * Syncs users.sports_enabled (and platforms) the same way add_sport_access does, because
--     recompute_user_eligibility reads sports_enabled, not sport_entitlements.
--   * Calls recompute_user_eligibility only when the sport was newly added to sports_enabled,
--     or on INSERT, or when status changed to active. Repeat Stripe subscription.updated
--     events therefore do not recompute again.
--   * Stripe path: webhook upsert fires this trigger, then webhook calls add_sport_access,
--     which recomputes once more. Both are idempotent upserts on
--     (user_id, assessment_id, technique_id), so the duplicate run is harmless.
--   * Errors are swallowed with a WARNING so a recompute failure can never block a purchase.
--   * sport_entitlements.status CHECK allows only 'active', 'past_due', 'canceled'.
--     Stripe 'trialing' is stored as 'active' by stripe-webhook toEntitlementStatus().
--   * Does not remove anything on cancel. remove_sport_access stays as it is.
--   * Trigger functions are not callable directly by clients; EXECUTE is revoked below.

CREATE OR REPLACE FUNCTION public.tg_sport_entitlement_backfill_eligibility()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
  v_added boolean := false;
BEGIN
  IF NEW.sport NOT IN ('bjj', 'bodybuilding') THEN
    RETURN NEW;
  END IF;
  IF NEW.status <> 'active' THEN
    RETURN NEW;
  END IF;
  IF NEW.expires_at IS NOT NULL AND NEW.expires_at <= now() THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'UPDATE'
     AND OLD.status = 'active'
     AND OLD.expires_at IS NOT DISTINCT FROM NEW.expires_at THEN
    -- Already active before this update: nothing new was activated.
    RETURN NEW;
  END IF;

  BEGIN
    UPDATE public.users u
       SET sports_enabled = (SELECT array_agg(DISTINCT e) FROM unnest(COALESCE(u.sports_enabled, ARRAY['general']::text[]) || ARRAY[NEW.sport]) e),
           platforms      = (SELECT array_agg(DISTINCT e) FROM unnest(COALESCE(u.platforms, ARRAY['general']::text[]) || ARRAY[NEW.sport]) e)
     WHERE u.id = NEW.user_id
       AND NOT (NEW.sport = ANY (COALESCE(u.sports_enabled, ARRAY[]::text[])));
    v_added := FOUND;

    IF v_added OR TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND OLD.status IS DISTINCT FROM 'active') THEN
      PERFORM public.recompute_user_eligibility(NEW.user_id);
    END IF;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'sport entitlement backfill failed for user % sport %: %', NEW.user_id, NEW.sport, SQLERRM;
  END;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION public.tg_sport_entitlement_backfill_eligibility() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS zz_sport_entitlement_backfill_eligibility ON public.sport_entitlements;
CREATE TRIGGER zz_sport_entitlement_backfill_eligibility
AFTER INSERT OR UPDATE OF status, expires_at ON public.sport_entitlements
FOR EACH ROW
EXECUTE FUNCTION public.tg_sport_entitlement_backfill_eligibility();

-- Rollback (staged):
-- DROP TRIGGER IF EXISTS zz_sport_entitlement_backfill_eligibility ON public.sport_entitlements;
-- DROP FUNCTION IF EXISTS public.tg_sport_entitlement_backfill_eligibility();
