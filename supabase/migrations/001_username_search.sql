-- ============================================================================
-- vonChat Migration 001: Username Search and Profile Discovery
-- Project: foqsoghrfavskuyjxckc.supabase.co
-- ============================================================================

-- 1. Ensure profiles table has all required columns and constraints
create table if not exists public.profiles (
  id text primary key, -- Firebase UID
  email text unique not null,
  username text unique,
  username_normalized text unique,
  display_name text not null,
  avatar_url text,
  avatar_color text default 'bg-[#E50914] text-white',
  bio text,
  is_online boolean default true,
  last_seen_at timestamptz default timezone('utc'::text, now()),
  is_verified boolean default false,
  is_discoverable boolean default true,
  chat_wallpaper text default 'wp-1',
  created_at timestamptz default timezone('utc'::text, now()),
  updated_at timestamptz default timezone('utc'::text, now())
);

-- Indexes for performance and uniqueness enforcement
create index if not exists idx_profiles_username_normalized on public.profiles(username_normalized);
create index if not exists idx_profiles_display_name on public.profiles(display_name);

-- Helper function to extract Firebase UID from JWT claims safely
create or replace function public.get_firebase_uid()
returns text
language sql
stable
as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    nullif((current_setting('request.jwt.claims', true)::json->>'sub'), '')
  );
$$;

-- Trigger to automatically update updated_at timestamp
create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = timezone('utc'::text, now());
  return new;
end;
$$;

drop trigger if exists tr_profiles_updated_at on public.profiles;
create trigger tr_profiles_updated_at
  before update on public.profiles
  for each row execute function public.handle_updated_at();

-- 2. Secure Search Function: search_users
create or replace function public.search_users(search_term text)
returns setof public.profiles
language sql
security definer
set search_path = public
as $$
  select *
  from public.profiles
  where is_discoverable = true
    and id != public.get_firebase_uid()
    and (
      username_normalized like '%' || lower(trim(leading '@' from search_term)) || '%'
      or lower(display_name) like '%' || lower(trim(search_term)) || '%'
    )
    and id not in (
      select blocked_id from public.blocked_users where blocker_id = public.get_firebase_uid()
      union
      select blocker_id from public.blocked_users where blocked_id = public.get_firebase_uid()
    )
  limit 25;
$$;

-- Grant execution permissions
grant execute on function public.search_users(text) to authenticated, anon;

-- 3. Row Level Security (RLS) Policies for Profiles
alter table public.profiles enable row level security;

drop policy if exists "Profiles viewable by authenticated users" on public.profiles;
create policy "Profiles viewable by authenticated users"
  on public.profiles for select
  using (public.get_firebase_uid() is not null);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (id = public.get_firebase_uid())
  with check (id = public.get_firebase_uid());

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (id = public.get_firebase_uid());
