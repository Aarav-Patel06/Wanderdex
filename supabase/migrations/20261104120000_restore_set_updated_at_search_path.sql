-- Wanderdex: put back `set search_path = ''` on set_updated_at() (the visits.updated_at trigger).
-- The init migration created it with that setting. Another app on the same Supabase project later
-- ran `create or replace function public.set_updated_at()` with the same body but no search_path,
-- which dropped the setting. That app no longer uses this function.

alter function public.set_updated_at() set search_path = '';
