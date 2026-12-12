-- Places table (hosted on Superbloom bloom project: rwpiuaaqoefpbnximrsq).
-- Canonical apply script also lives in bloom-web: scripts/supabase_places.sql

create table if not exists public.places (
  id bigint generated always as identity primary key,
  name text not null,
  area text not null,
  category text not null,
  status text not null default 'active' check (status in ('active', 'inactive', 'complete')),
  active boolean not null default true,
  notes text,
  created_at timestamptz not null default now(),
  unique (name, area, category)
);

create index if not exists places_area_category_idx on public.places (area, category);

alter table public.places enable row level security;

create or replace function public.places_is_allowed_user()
returns boolean
language sql
stable
security definer
set search_path = public, auth
as $$
  select exists (
    select 1
    from auth.users u
    where u.id = auth.uid()
      and lower(u.email) in (
        'zack.dinh@gmail.com',
        'abbyherold@gmail.com'
      )
  );
$$;

revoke all on public.places from anon;

drop policy if exists "Allowed user read" on public.places;
drop policy if exists "Allowed user insert" on public.places;
drop policy if exists "Allowed user update" on public.places;
drop policy if exists "Allowed user delete" on public.places;

create policy "Allowed user read"
  on public.places
  for select
  to authenticated
  using (public.places_is_allowed_user());

create policy "Allowed user insert"
  on public.places
  for insert
  to authenticated
  with check (public.places_is_allowed_user());

create policy "Allowed user update"
  on public.places
  for update
  to authenticated
  using (public.places_is_allowed_user())
  with check (public.places_is_allowed_user());

create policy "Allowed user delete"
  on public.places
  for delete
  to authenticated
  using (public.places_is_allowed_user());

grant select, insert, update, delete on public.places to authenticated;
grant select, insert, update, delete on public.places to service_role;
