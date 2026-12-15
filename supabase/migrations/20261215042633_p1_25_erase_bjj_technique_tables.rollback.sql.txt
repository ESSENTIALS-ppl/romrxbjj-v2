-- 20261214170200_p1_25_erase_bjj_technique_tables_revert.sql
-- DRAFT. Restores p1_25_complete_account_deletion byte-for-byte (md5 e6c5ede920bd8e2b0525f0ccfd1f23d8).
begin;

CREATE OR REPLACE FUNCTION public.p1_25_complete_account_deletion(p_request_id uuid, p_mode text DEFAULT 'dry_run'::text, p_expected jsonb DEFAULT NULL::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
DECLARE
  v_mode text := lower(btrim(coalesce(p_mode, '')));
  v_req record;
  v_excl text;
  v_cleanup jsonb;
  v_plan jsonb;
  v_n bigint;
  v_cf bigint := 0;
  v_pe bigint := 0;
  v_pub bigint := 0;
  v_auth bigint := 0;
  v_done timestamptz;
BEGIN
  IF v_mode NOT IN ('dry_run', 'apply') THEN RAISE EXCEPTION 'p_mode must be dry_run or apply'; END IF;
  IF p_request_id IS NULL THEN RAISE EXCEPTION 'request id required'; END IF;

  SELECT d.id, d.user_id, d.status INTO v_req
  FROM public.account_deletion_requests d WHERE d.id = p_request_id
  FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'deletion request not found'; END IF;
  IF v_req.status NOT IN ('requested', 'in_progress') THEN
    RAISE EXCEPTION 'deletion request is %, not open: refused', v_req.status;
  END IF;
  v_excl := public.p1_25_exclusion_class(v_req.user_id);
  IF v_excl IS NOT NULL THEN
    RAISE EXCEPTION 'account is excluded (%): completion refused', v_excl;
  END IF;

  -- v5: the plan = per-table counts this completion would erase, computed inside this transaction
  -- with the request row locked. A dry run returns it; an apply must be given the dry run's plan
  -- (p_expected) and stops, erasing nothing, if the counts differ.
  v_cleanup := public.p1_25_cleanup_at_completion(v_req.user_id, 'dry_run');
  v_plan := v_cleanup -> 'table_counts';
  IF to_regclass('public.client_feedback') IS NOT NULL THEN
    SELECT count(*) INTO v_n FROM public.client_feedback WHERE user_id = v_req.user_id;
    v_plan := v_plan || jsonb_build_object('public.client_feedback', v_n);
  END IF;
  IF to_regclass('public.product_events') IS NOT NULL THEN
    SELECT count(*) INTO v_n FROM public.product_events WHERE user_id = v_req.user_id;
    v_plan := v_plan || jsonb_build_object('public.product_events', v_n);
  END IF;
  SELECT count(*) INTO v_n FROM public.users WHERE id = v_req.user_id;
  v_plan := v_plan || jsonb_build_object('public.users', v_n);
  SELECT count(*) INTO v_n FROM auth.users WHERE id = v_req.user_id;
  v_plan := v_plan || jsonb_build_object('auth.users', v_n);

  IF v_mode = 'dry_run' THEN
    RETURN jsonb_build_object(
      'ok', true, 'mode', 'dry_run', 'request_status', v_req.status,
      'emails_matched', v_cleanup -> 'emails_matched',
      'expected', v_plan, 'written', false
    );
  END IF;

  IF p_expected IS NULL THEN
    RAISE EXCEPTION 'apply needs p_expected = the "expected" object from the recorded dry run: stopped';
  END IF;
  IF p_expected IS DISTINCT FROM v_plan THEN
    RAISE EXCEPTION 'counts differ from the recorded dry run (expected %, now %): stopped, nothing erased', p_expected, v_plan;
  END IF;

  -- 1) Email-matched cleanup FIRST, while auth.users / public.users still hold the email.
  v_cleanup := public.p1_25_cleanup_at_completion(v_req.user_id, 'apply');

  -- 2) v5: the user's feedback and product events, matched on user_id, BEFORE auth.users is deleted
  --    (their FK is ON DELETE SET NULL, which would otherwise leave them unlinked and unpurgeable).
  IF to_regclass('public.client_feedback') IS NOT NULL THEN
    DELETE FROM public.client_feedback WHERE user_id = v_req.user_id;
    GET DIAGNOSTICS v_cf = ROW_COUNT;
  END IF;
  IF to_regclass('public.product_events') IS NOT NULL THEN
    DELETE FROM public.product_events WHERE user_id = v_req.user_id;
    GET DIAGNOSTICS v_pe = ROW_COUNT;
  END IF;

  -- 3) The existing manual deletes (runbook step 4): live account rows. CASCADE children go with them.
  DELETE FROM public.users WHERE id = v_req.user_id;
  GET DIAGNOSTICS v_pub = ROW_COUNT;
  DELETE FROM auth.users WHERE id = v_req.user_id;
  GET DIAGNOSTICS v_auth = ROW_COUNT;

  -- The rows actually erased must equal the plan too (e.g. a row added after the count); else roll back.
  v_cleanup := (v_cleanup -> 'table_counts')
    || CASE WHEN v_plan ? 'public.client_feedback' THEN jsonb_build_object('public.client_feedback', v_cf) ELSE '{}'::jsonb END
    || CASE WHEN v_plan ? 'public.product_events' THEN jsonb_build_object('public.product_events', v_pe) ELSE '{}'::jsonb END
    || jsonb_build_object('public.users', v_pub, 'auth.users', v_auth);
  IF v_cleanup IS DISTINCT FROM v_plan THEN
    RAISE EXCEPTION 'erased counts differ from the recorded dry run (expected %, erased %): stopped, rolled back', v_plan, v_cleanup;
  END IF;

  -- 4) Mark completed (the touch trigger stamps completed_at).
  UPDATE public.account_deletion_requests SET status = 'completed' WHERE id = v_req.id
  RETURNING completed_at INTO v_done;

  RETURN jsonb_build_object(
    'ok', true, 'mode', 'apply', 'erased', v_cleanup,
    'request_status', 'completed', 'completed_at', v_done, 'written', true
  );
END
$function$;

do $$
begin
  if md5(pg_get_functiondef('public.p1_25_complete_account_deletion(uuid,text,jsonb)'::regprocedure)) <> 'e6c5ede920bd8e2b0525f0ccfd1f23d8' then
    raise exception 'restore did not match the original function';
  end if;
end $$;

commit;
