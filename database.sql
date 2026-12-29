-- GreenGrow: production-oriented fresh Supabase schema
-- Safe for a fresh project: no DROP statements and no demo credentials.
-- Run once in Supabase SQL Editor after creating the project.

begin;

create extension if not exists pgcrypto;

-- User profile records are linked to Supabase Auth. The app must never
-- insert a user role directly; auth triggers create user/profile rows.
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default 'GreenGrow User',
  email text not null,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now(),
  last_active timestamptz
);

create table if not exists public.profiles (
  id uuid primary key references public.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  profile_image text,
  updated_at timestamptz not null default now()
);

create table if not exists public.trees (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  tree_type text not null,
  location text not null,
  date text not null,
  image_url text,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.growth_updates (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  tree_id uuid references public.trees(id) on delete cascade,
  date text not null,
  notes text,
  image_path text,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  tree_id uuid references public.trees(id) on delete cascade,
  reminder_type text not null,
  scheduled_at timestamptz not null,
  message text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.contributions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  tree_id uuid references public.trees(id) on delete cascade,
  contribution_type text not null,
  amount integer not null default 1 check (amount >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.botanist_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  question text not null,
  answer text,
  status text not null default 'pending' check (status in ('pending','answered')),
  created_at timestamptz not null default now()
);

create index if not exists idx_trees_user_id on public.trees(user_id);
create index if not exists idx_trees_status on public.trees(status);
create index if not exists idx_trees_created_at on public.trees(created_at desc);
create index if not exists idx_growth_user_id on public.growth_updates(user_id);
create index if not exists idx_growth_tree_id on public.growth_updates(tree_id);
create index if not exists idx_growth_status on public.growth_updates(status);
create index if not exists idx_reminders_user_id on public.reminders(user_id);
create index if not exists idx_reminders_active_scheduled on public.reminders(active, scheduled_at);
create index if not exists idx_contributions_user_id on public.contributions(user_id);
create index if not exists idx_questions_user_id on public.botanist_questions(user_id);
create index if not exists idx_questions_status on public.botanist_questions(status);

-- Verified tree plantings count as contributions. The trigger runs with
-- database privileges so users never receive direct write access to this table.
create or replace function public.record_verified_tree_contribution()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.status = 'verified'
     and (tg_op = 'INSERT' or old.status is distinct from new.status)
     and not exists (
       select 1
       from public.contributions c
       where c.tree_id = new.id
         and c.contribution_type = 'tree_planting'
     ) then
    insert into public.contributions (
      user_id, tree_id, contribution_type, amount
    ) values (
      new.user_id, new.id, 'tree_planting', 1
    );
  end if;
  return new;
end;
$$;
revoke all on function public.record_verified_tree_contribution() from public, anon, authenticated;

drop trigger if exists trg_verified_tree_contribution on public.trees;
create trigger trg_verified_tree_contribution
after insert or update of status on public.trees
for each row execute function public.record_verified_tree_contribution();

insert into public.contributions (user_id, tree_id, contribution_type, amount)
select t.user_id, t.id, 'tree_planting', 1
from public.trees t
where t.status = 'verified'
  and not exists (
    select 1
    from public.contributions c
    where c.tree_id = t.id
      and c.contribution_type = 'tree_planting'
  );

-- Privileged helper avoids RLS recursion when checking admin privileges.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.users u
    where u.id = auth.uid() and u.role = 'admin'
  );
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- Admin-only role management. The client cannot choose or bypass the role.
create or replace function public.set_user_role(
  target_user_id uuid,
  target_role text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'not authorized';
  end;
  if target_role not in ('user', 'admin') then
    raise exception 'invalid role';
  end;
  update public.users
  set role = target_role
  where id = target_user_id;
  if not found then
    raise exception 'user not found';
  end;
end;
$$;

revoke all on function public.set_user_role(uuid, text) from public, anon;
grant execute on function public.set_user_role(uuid, text) to authenticated;

-- Create a profile record whenever Supabase Auth creates a user.
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  display_name text;
begin
  display_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'name'), ''),
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    split_part(new.email, '@', 1),
    'GreenGrow User'
  );
  insert into public.users(id, name, email, role)
  values (new.id, display_name, coalesce(new.email, ''), 'user')
  on conflict (id) do update
    set name = excluded.name,
        email = excluded.email;
  insert into public.profiles(id, full_name)
  values (new.id, display_name)
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Keep email changes from Auth reflected in the public user record.
create or replace function public.handle_auth_user_update()
returns trigger
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
begin
  update public.users
  set email = coalesce(new.email, email)
  where id = new.id;
  return new;
end;
$$;

drop trigger if exists trg_auth_user_created on auth.users;
create trigger trg_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

drop trigger if exists trg_auth_user_updated on auth.users;
create trigger trg_auth_user_updated
after update of email on auth.users
for each row execute function public.handle_auth_user_update();

-- Safely repair the currently authenticated user's application rows.
-- SECURITY DEFINER is required because clients must not be allowed to create
-- public.users rows or choose a role. The function always uses auth.uid().
create or replace function public.ensure_my_profile()
returns void
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  auth_user auth.users%rowtype;
  display_name text;
begin
  if auth.uid() is null then
    raise exception 'Authentication is required to create a profile';
  end if;

  select * into auth_user
  from auth.users
  where id = auth.uid();

  if not found then
    raise exception 'The authenticated account was not found';
  end if;

  display_name := coalesce(
    nullif(trim(auth_user.raw_user_meta_data->>'name'), ''),
    nullif(trim(auth_user.raw_user_meta_data->>'full_name'), ''),
    nullif(split_part(coalesce(auth_user.email, ''), '@', 1), ''),
    'GreenGrow User'
  );

  insert into public.users as existing_user (id, name, email, role)
  values (auth_user.id, display_name, coalesce(auth_user.email, ''), 'user')
  on conflict (id) do update
    set email = excluded.email,
        name = case
          when existing_user.name is null
            or trim(existing_user.name) = ''
            or existing_user.name = 'GreenGrow User'
          then excluded.name
          else existing_user.name
        end;

  insert into public.profiles as existing_profile (id, full_name)
  values (auth_user.id, display_name)
  on conflict (id) do update
    set full_name = case
      when existing_profile.full_name is null
        or trim(existing_profile.full_name) = ''
        or existing_profile.full_name = 'GreenGrow User'
      then excluded.full_name
      else existing_profile.full_name
    end;
end;
$$;
revoke all on function public.ensure_my_profile() from public, anon;
grant execute on function public.ensure_my_profile() to authenticated;

-- Backfill Auth accounts that existed before this SQL was installed.
-- This is essential when migrating an existing Auth user into a fresh public schema.
insert into public.users as existing_user (id, name, email, role)
select
  au.id,
  coalesce(nullif(trim(au.raw_user_meta_data->>'name'), ''),
           nullif(trim(au.raw_user_meta_data->>'full_name'), ''),
           split_part(coalesce(au.email, ''), '@', 1),
           'GreenGrow User'),
  coalesce(au.email, ''),
  'user'
from auth.users au
on conflict (id) do update
  set email = excluded.email,
      name = coalesce(nullif(existing_user.name, ''), excluded.name);

insert into public.profiles (id, full_name)
select u.id, u.name from public.users u
on conflict (id) do nothing;


-- Updated timestamp maintenance for profiles.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Leaderboard exposes only aggregate tree counts and display names to signed-in users.
create or replace function public.get_leaderboard()
returns table(user_id uuid, name text, tree_count bigint)
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select t.user_id,
         coalesce(nullif(p.full_name, ''), u.name, 'GreenGrow User') as name,
         count(*)::bigint as tree_count
  from public.trees t
  join public.users u on u.id = t.user_id
  left join public.profiles p on p.id = t.user_id
  where t.status = 'verified'
  group by t.user_id, u.name, p.full_name
  order by tree_count desc, name asc;
$$;
revoke all on function public.get_leaderboard() from public, anon;
grant execute on function public.get_leaderboard() to authenticated;

-- Enable RLS on all application tables.
alter table public.users enable row level security;
alter table public.profiles enable row level security;
alter table public.trees enable row level security;
alter table public.growth_updates enable row level security;
alter table public.reminders enable row level security;
alter table public.contributions enable row level security;
alter table public.botanist_questions enable row level security;

-- Explicit API grants; RLS remains the row-level authorization layer.
grant select on public.users, public.profiles, public.trees, public.growth_updates,
  public.reminders, public.contributions, public.botanist_questions to authenticated;
grant insert, update, delete on public.profiles, public.trees, public.growth_updates,
  public.reminders, public.botanist_questions to authenticated;
grant insert, update, delete on public.contributions to authenticated;
revoke all on public.users from anon, authenticated;
grant select on public.users to authenticated;
grant update (name, last_active) on public.users to authenticated;

-- Recreate named policies for deterministic reruns.
drop policy if exists users_select_self_or_admin on public.users;
create policy users_select_self_or_admin on public.users
for select to authenticated using (id = auth.uid() or public.is_admin());
-- Clients cannot create users or promote roles. Auth triggers are privileged.
revoke insert, delete on public.users from anon, authenticated;
revoke update on public.users from anon, authenticated;
grant update (name, last_active) on public.users to authenticated;
drop policy if exists users_update_self_name on public.users;
create policy users_update_self_name on public.users
for update to authenticated
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

-- Profile data: a user may read/write their own; admins can manage all.
drop policy if exists profiles_select_self_or_admin on public.profiles;
create policy profiles_select_self_or_admin on public.profiles
for select to authenticated using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self on public.profiles
for insert to authenticated with check (id = auth.uid());
drop policy if exists profiles_update_self_or_admin on public.profiles;
create policy profiles_update_self_or_admin on public.profiles
for update to authenticated using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

-- Tree submissions are visible to signed-in community users; owners submit,
-- administrators alone can change verification status.
drop policy if exists trees_select_authenticated on public.trees;
create policy trees_select_authenticated on public.trees
for select to authenticated using (true);
drop policy if exists trees_insert_own on public.trees;
create policy trees_insert_own on public.trees
for insert to authenticated with check (user_id = auth.uid() and status = 'pending');
drop policy if exists trees_update_admin on public.trees;
create policy trees_update_admin on public.trees
for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists trees_delete_owner_or_admin on public.trees;
create policy trees_delete_owner_or_admin on public.trees
for delete to authenticated using (user_id = auth.uid() or public.is_admin());

-- Growth updates: users see and submit their own; admins see and moderate all.
drop policy if exists growth_select_owner_or_admin on public.growth_updates;
create policy growth_select_owner_or_admin on public.growth_updates
for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists growth_insert_owner on public.growth_updates;
create policy growth_insert_owner on public.growth_updates
for insert to authenticated with check (user_id = auth.uid() and status = 'pending');
drop policy if exists growth_update_admin on public.growth_updates;
create policy growth_update_admin on public.growth_updates
for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists growth_delete_owner_or_admin on public.growth_updates;
create policy growth_delete_owner_or_admin on public.growth_updates
for delete to authenticated using (user_id = auth.uid() or public.is_admin());

-- Reminders are user-private; admins may inspect/manage them.
drop policy if exists reminders_owner_or_admin on public.reminders;
create policy reminders_owner_or_admin on public.reminders
for all to authenticated using (user_id = auth.uid() or public.is_admin())
with check (user_id = auth.uid() or public.is_admin());

-- Contributions are read-only for users; admin-only management.
drop policy if exists contributions_select_owner_or_admin on public.contributions;
create policy contributions_select_owner_or_admin on public.contributions
for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists contributions_admin_manage on public.contributions;
create policy contributions_admin_manage on public.contributions
for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Botanist Q&A: user owns their question; admin can answer/manage.
drop policy if exists questions_select_owner_or_admin on public.botanist_questions;
create policy questions_select_owner_or_admin on public.botanist_questions
for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists questions_insert_owner on public.botanist_questions;
create policy questions_insert_owner on public.botanist_questions
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists questions_update_admin on public.botanist_questions;
create policy questions_update_admin on public.botanist_questions
for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- Storage buckets. Public reads for tree/profile images; growth photos private.
insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values
  ('tree_images', 'tree_images', true, 10485760,
   array['image/jpeg','image/png','image/webp','image/avif','image/heic','image/heif']),
  ('user_assets', 'user_assets', true, 5242880, array['image/jpeg','image/png','image/webp']),
  ('growth_updates', 'growth_updates', false, 10485760, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Storage policies are restricted to paths beginning with the authenticated UID.
drop policy if exists tree_images_owner_upload on storage.objects;
create policy tree_images_owner_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'tree_images' and (storage.foldername(name))[1] = auth.uid()::text
);
drop policy if exists tree_images_owner_update on storage.objects;
create policy tree_images_owner_update on storage.objects
for update to authenticated using (
  bucket_id = 'tree_images' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
) with check (
  bucket_id = 'tree_images' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);
drop policy if exists tree_images_owner_delete on storage.objects;
create policy tree_images_owner_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'tree_images' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);

drop policy if exists user_assets_owner_upload on storage.objects;
create policy user_assets_owner_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'user_assets' and (storage.foldername(name))[1] = auth.uid()::text
);
drop policy if exists user_assets_owner_update on storage.objects;
create policy user_assets_owner_update on storage.objects
for update to authenticated using (
  bucket_id = 'user_assets' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
) with check (
  bucket_id = 'user_assets' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);
drop policy if exists user_assets_owner_delete on storage.objects;
create policy user_assets_owner_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'user_assets' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);

drop policy if exists growth_images_owner_upload on storage.objects;
create policy growth_images_owner_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'growth_updates' and (storage.foldername(name))[1] = auth.uid()::text
);
drop policy if exists growth_images_owner_read on storage.objects;
create policy growth_images_owner_read on storage.objects
for select to authenticated using (
  bucket_id = 'growth_updates' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);
drop policy if exists growth_images_owner_update on storage.objects;
create policy growth_images_owner_update on storage.objects
for update to authenticated using (
  bucket_id = 'growth_updates' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
) with check (
  bucket_id = 'growth_updates' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);
drop policy if exists growth_images_owner_delete on storage.objects;
create policy growth_images_owner_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'growth_updates' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin())
);

-- Enable realtime for tables currently consumed by Flutter streams.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'trees'
  ) then alter publication supabase_realtime add table public.trees; end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'growth_updates'
  ) then alter publication supabase_realtime add table public.growth_updates; end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'profiles'
  ) then alter publication supabase_realtime add table public.profiles; end if;
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'botanist_questions'
  ) then alter publication supabase_realtime add table public.botanist_questions; end if;
end $$;

commit;

-- AFTER RUNNING THIS SCRIPT, create your first administrator using Auth UI,
-- then run the one-time role assignment shown in the migration guide.

-- Make newly created RPCs available to the PostgREST API.
notify pgrst, 'reload schema';
