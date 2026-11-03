-- Lock the dashboard's data so only signed-in, approved staff can read or save it.
--
-- Run this in Supabase: SQL Editor -> New query -> paste -> Run.
-- Only run it once the sign-in version of the dashboard is live, or the
-- current live site (which has no sign-in) will stop loading data.

-- 1. Approved staff list. Add rows in Table Editor -> staff_allowlist.
--    Emails live only in the database, never in this repo.
create table if not exists public.staff_allowlist (
  email text primary key check (email = lower(trim(email)))
);

-- No policies on purpose: the browser can't read or change this list at all.
alter table public.staff_allowlist enable row level security;
revoke all on public.staff_allowlist from anon, authenticated;

-- 2. "Is the signed-in person on the list?" check used by the rules below.
create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.staff_allowlist
    where email = lower(auth.jwt() ->> 'email')
  );
$$;

revoke execute on function public.is_staff() from public, anon;
grant execute on function public.is_staff() to authenticated;

-- 3. Lock app_state.
alter table public.app_state enable row level security;

-- Remove any existing rules first: rules add together, so an old
-- "allow everyone" rule would quietly undo the lock.
do $$
declare p record;
begin
  for p in select policyname from pg_policies
           where schemaname = 'public' and tablename = 'app_state'
  loop
    execute format('drop policy %I on public.app_state', p.policyname);
  end loop;
end $$;

-- Signed-out visitors get nothing.
revoke all on public.app_state from anon;

-- Approved staff can read and save (the app saves with upsert = insert + update).
-- No delete rule: the app never deletes rows.
create policy "staff can read" on public.app_state
  for select to authenticated using (public.is_staff());

create policy "staff can add" on public.app_state
  for insert to authenticated with check (public.is_staff());

create policy "staff can update" on public.app_state
  for update to authenticated using (public.is_staff()) with check (public.is_staff());

-- To check it worked, run:
--   select policyname, cmd, roles from pg_policies where tablename = 'app_state';
-- You should see exactly the three rules above.
