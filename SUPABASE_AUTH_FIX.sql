-- GreenGrow authentication/profile repair
-- Run this in Supabase Dashboard -> SQL Editor AFTER database.sql.
-- Safe to run again. It does not delete users, profiles, or admin roles.

begin;

-- Keep the Auth trigger functions aligned with the app's signup metadata.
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
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'GreenGrow User'
  );

  insert into public.users as existing_user (id, name, email, role)
  values (new.id, display_name, coalesce(new.email, ''), 'user')
  on conflict (id) do update
    set email = excluded.email,
        name = case
          when existing_user.name is null
            or trim(existing_user.name) = ''
            or existing_user.name = 'GreenGrow User'
          then excluded.name
          else existing_user.name
        end;

  insert into public.profiles (id, full_name)
  values (new.id, display_name)
  on conflict (id) do nothing;

  return new;
end;
$$;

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

-- Repairs this signed-in user's rows without allowing the app to choose a role.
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

  -- The profile table references public.users, so the users row is created first.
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

-- Backfill every Auth account created before the trigger/schema was installed.
-- Existing roles are preserved; this script never promotes an account to admin.
insert into public.users as existing_user (id, name, email, role)
select
  au.id,
  coalesce(
    nullif(trim(au.raw_user_meta_data->>'name'), ''),
    nullif(trim(au.raw_user_meta_data->>'full_name'), ''),
    nullif(split_part(coalesce(au.email, ''), '@', 1), ''),
    'GreenGrow User'
  ),
  coalesce(au.email, ''),
  'user'
from auth.users au
on conflict (id) do update
  set email = excluded.email,
      name = case
        when existing_user.name is null
          or trim(existing_user.name) = ''
          or existing_user.name = 'GreenGrow User'
        then excluded.name
        else existing_user.name
      end;

insert into public.profiles (id, full_name)
select u.id, u.name
from public.users u
on conflict (id) do nothing;

-- Keep profile-name and activity updates limited to the owner or an admin.
revoke update on public.users from anon, authenticated;
grant update (name, last_active) on public.users to authenticated;
drop policy if exists users_update_self_name on public.users;
create policy users_update_self_name on public.users
for update to authenticated
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

-- Users can ask questions; administrators can read and answer them.
drop policy if exists questions_select_owner_or_admin on public.botanist_questions;
create policy questions_select_owner_or_admin on public.botanist_questions
for select to authenticated
using (user_id = auth.uid() or public.is_admin());
drop policy if exists questions_insert_owner on public.botanist_questions;
create policy questions_insert_owner on public.botanist_questions
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists questions_update_admin on public.botanist_questions;
create policy questions_update_admin on public.botanist_questions
for update to authenticated
using (public.is_admin()) with check (public.is_admin());

-- Store one contribution for each tree once it is verified.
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
revoke all on function public.record_verified_tree_contribution()
  from public, anon, authenticated;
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

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'botanist_questions'
  ) then
    alter publication supabase_realtime add table public.botanist_questions;
  end if;
end $$;

-- Repair the storage bucket and owner path policies used by Add Tree.
insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values
  ('tree_images', 'tree_images', true, 10485760,
   array['image/jpeg','image/png','image/webp','image/avif','image/heic','image/heif'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists tree_images_owner_upload on storage.objects;
create policy tree_images_owner_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'tree_images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists tree_images_owner_update on storage.objects;
create policy tree_images_owner_update on storage.objects
for update to authenticated using (
  bucket_id = 'tree_images'
  and (storage.foldername(name))[1] = auth.uid()::text
) with check (
  bucket_id = 'tree_images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists tree_images_owner_delete on storage.objects;
create policy tree_images_owner_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'tree_images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- Repair tree submission permissions in projects created from an earlier schema.
grant insert, select on public.trees to authenticated;
drop policy if exists trees_insert_own on public.trees;
create policy trees_insert_own on public.trees
for insert to authenticated
with check (user_id = auth.uid() and status = 'pending');

commit;

-- Refresh the API schema cache so the Flutter client can call the new RPC.
notify pgrst, 'reload schema';

-- Verification query (run separately if desired):
-- select au.id, au.email, au.email_confirmed_at,
--        u.name, u.role, p.full_name
-- from auth.users au
-- left join public.users u on u.id = au.id
-- left join public.profiles p on p.id = au.id
-- order by au.created_at desc;
