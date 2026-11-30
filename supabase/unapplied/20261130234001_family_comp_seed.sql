-- UNAPPLIED seed. Apply only after 20261130234000_family_comp.sql, and only with Jim's yes.
-- Marks two user ids as family_comp. Does not update public.users (live billing columns stay as they are).
-- No names in this file. Revert: 20261130234001_family_comp_seed.revert.sql.
-- Row backup (billing columns only, captured 2026-11-30 5:26 PM ET): 20261130234001_family_comp_users_backup.sql.

INSERT INTO public.family_comp (user_id, reason_code)
VALUES
  ('64356ecc-07f3-469a-820c-460ce0c01bba', 'family_comp'),
  ('f6fc91d5-692f-48a0-9602-76ddeeeeaa80', 'family_comp');
