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
