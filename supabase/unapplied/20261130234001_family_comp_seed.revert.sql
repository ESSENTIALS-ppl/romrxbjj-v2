-- UNAPPLIED seed undo. Use only after the seed was applied, and only with Jim's yes.
-- Removes the two grants. Does not change public.users rows.

DELETE FROM public.family_comp
WHERE user_id IN (
  '64356ecc-07f3-469a-820c-460ce0c01bba',
  'f6fc91d5-692f-48a0-9602-76ddeeeeaa80'
)
AND revoked_at IS NULL;
