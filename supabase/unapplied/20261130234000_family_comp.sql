-- UNAPPLIED. Not in supabase/migrations, so the Supabase CLI will not push it.
-- Needs Jim's yes before anyone applies it, and only via MCP apply_migration with this exact SQL.
-- Revert: 20261130234000_family_comp.revert.sql (same folder).
-- Apply before the seed file and before deploying the function guards. Do not apply in this build.
--
-- Permanent family-comp grants, keyed by user_id. Server-only. No names in this file.
-- One active grant per user. Access continues to use public.users.base_status = 'active'.
-- The guard keeps a granted user active, forbids a new expiry or a Stripe subscription id,
-- and rejects cancel flags. Clearing expiry or subscription ids is allowed.

CREATE TABLE public.family_comp (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES public.users(id) ON DELETE RESTRICT,
  granted_at timestamptz NOT NULL DEFAULT now(),
  granted_by uuid REFERENCES public.users(id) ON DELETE RESTRICT,
  revoked_at timestamptz,
  reason_code text,
  CONSTRAINT family_comp_revoke_order CHECK (revoked_at IS NULL OR revoked_at >= granted_at)
);

COMMENT ON TABLE public.family_comp IS
  'Permanent complimentary Base access, keyed by user_id. Server-only. No client policies.';

CREATE UNIQUE INDEX family_comp_one_active
  ON public.family_comp (user_id)
  WHERE revoked_at IS NULL;

CREATE INDEX family_comp_user_id_idx ON public.family_comp (user_id);

ALTER TABLE public.family_comp ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.family_comp FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.family_comp TO service_role;

CREATE OR REPLACE FUNCTION public.is_family_comp(p_user_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.family_comp
    WHERE user_id = p_user_id
      AND revoked_at IS NULL
  );
$$;

REVOKE ALL ON FUNCTION public.is_family_comp(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.is_family_comp(uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.family_comp_guard_users()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_family_comp(NEW.id) THEN
    RETURN NEW;
  END IF;
  IF NEW.base_status IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'family_comp_guard: will not set base_status=% for an active grant (user %)',
      NEW.base_status, left(NEW.id::text, 8);
  END IF;
  IF NEW.base_canceled_at IS NOT NULL OR NEW.base_cancel_at_period_end IS TRUE THEN
    RAISE EXCEPTION 'family_comp_guard: will not set cancel flags for an active grant (user %)',
      left(NEW.id::text, 8);
  END IF;
  IF NEW.base_expiry IS DISTINCT FROM OLD.base_expiry AND NEW.base_expiry IS NOT NULL THEN
    RAISE EXCEPTION 'family_comp_guard: will not set or change base_expiry for an active grant (user %)',
      left(NEW.id::text, 8);
  END IF;
  IF NEW.base_stripe_subscription_id IS DISTINCT FROM OLD.base_stripe_subscription_id
     AND NEW.base_stripe_subscription_id IS NOT NULL THEN
    RAISE EXCEPTION 'family_comp_guard: will not set a Base Stripe subscription for an active grant (user %)',
      left(NEW.id::text, 8);
  END IF;
  IF NEW.stripe_subscription_id IS DISTINCT FROM OLD.stripe_subscription_id
     AND NEW.stripe_subscription_id IS NOT NULL THEN
    RAISE EXCEPTION 'family_comp_guard: will not set a Stripe subscription for an active grant (user %)',
      left(NEW.id::text, 8);
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.family_comp_guard_users() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.family_comp_guard_users() TO service_role;

DROP TRIGGER IF EXISTS family_comp_guard_users ON public.users;
CREATE TRIGGER family_comp_guard_users
  BEFORE UPDATE OF base_status, base_canceled_at, base_cancel_at_period_end,
    base_expiry, base_stripe_subscription_id, stripe_subscription_id
  ON public.users
  FOR EACH ROW
  EXECUTE FUNCTION public.family_comp_guard_users();
