-- ============================================================
-- Bless OS - security setup (Supabase SQL Editor mein poora paste karke Run karo)
-- Isme sirf login/device/security ka record hota hai. User ke notes, camera,
-- mic ya screen ka koi data yahan nahi aata.
-- ============================================================

-- 1) Profile (account band karne ke liye)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  locked boolean not null default false
);
alter table public.profiles enable row level security;
drop policy if exists "profiles select own" on public.profiles;
create policy "profiles select own" on public.profiles for select using (auth.uid() = id);

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id) values (new.id) on conflict do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- 2) Devices (door se lock / data mitana)
create table if not exists public.devices (
  id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null default '' check (char_length(name) <= 80),
  status text not null default 'active' check (status in ('active','lock','wipe','wiped')),
  last_seen timestamptz not null default now(),
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);
alter table public.devices enable row level security;
drop policy if exists "devices select own" on public.devices;
drop policy if exists "devices insert own" on public.devices;
drop policy if exists "devices update own" on public.devices;
drop policy if exists "devices delete own" on public.devices;
create policy "devices select own" on public.devices for select using (auth.uid() = user_id);
create policy "devices insert own" on public.devices for insert with check (auth.uid() = user_id);
create policy "devices update own" on public.devices for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "devices delete own" on public.devices for delete using (auth.uid() = user_id);

-- 3) Login history (user ko apna history dikhta hai)
create table if not exists public.login_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  event text not null check (event in ('login','logout','pin_failed','remote_lock','remote_wipe','signout_others')),
  device text not null default '' check (char_length(device) <= 80),
  created_at timestamptz not null default now()
);
alter table public.login_events enable row level security;
drop policy if exists "events select own" on public.login_events;
drop policy if exists "events insert own" on public.login_events;
create policy "events select own" on public.login_events for select using (auth.uid() = user_id);
create policy "events insert own" on public.login_events for insert with check (auth.uid() = user_id);
create index if not exists login_events_user_idx on public.login_events (user_id, created_at desc);

-- 4) Galat login ki ginti (5 galat = 15 minute ke liye rok)
create table if not exists public.failed_logins (
  id bigint generated always as identity primary key,
  email text not null,
  created_at timestamptz not null default now()
);
alter table public.failed_logins enable row level security;   -- koi policy nahi: seedha koi access nahi
create index if not exists failed_logins_idx on public.failed_logins (email, created_at);

create or replace function public.login_allowed(p_email text) returns boolean
language sql security definer set search_path = public stable as $$
  select count(*) < 5 from public.failed_logins
  where email = lower(p_email) and created_at > now() - interval '15 minutes';
$$;

create or replace function public.record_failed_login(p_email text) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.failed_logins where created_at < now() - interval '1 day';
  insert into public.failed_logins (email) values (left(lower(p_email), 200));
end $$;

create or replace function public.clear_failed_logins() returns void
language sql security definer set search_path = public as $$
  delete from public.failed_logins
  where email = (select lower(email) from auth.users where id = auth.uid());
$$;

revoke all on function public.login_allowed(text) from public;
revoke all on function public.record_failed_login(text) from public;
revoke all on function public.clear_failed_logins() from public;
grant execute on function public.login_allowed(text) to anon, authenticated;
grant execute on function public.record_failed_login(text) to anon, authenticated;
grant execute on function public.clear_failed_logins() to authenticated;

-- 5) Reports (user aapko problem ya galat istemal report kare)
create table if not exists public.reports (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('security','abuse','bug','other')),
  message text not null check (char_length(message) between 1 and 1000),
  created_at timestamptz not null default now()
);
alter table public.reports enable row level security;
drop policy if exists "reports insert own" on public.reports;
drop policy if exists "reports select own" on public.reports;
create policy "reports insert own" on public.reports for insert with check (auth.uid() = user_id);
create policy "reports select own" on public.reports for select using (auth.uid() = user_id);

-- 6) App errors (sirf error ka message, user ka likha hua nahi)
create table if not exists public.error_logs (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users(id) on delete set null,
  message text not null check (char_length(message) <= 300),
  created_at timestamptz not null default now()
);
alter table public.error_logs enable row level security;
drop policy if exists "errors insert own" on public.error_logs;
create policy "errors insert own" on public.error_logs for insert to authenticated with check (auth.uid() = user_id);

-- 7) Permissions (kaun kya kar sakta hai, saaf-saaf)
revoke all on public.profiles, public.devices, public.login_events, public.failed_logins, public.reports, public.error_logs from anon;
revoke all on public.failed_logins from authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.devices to authenticated;
grant select, insert on public.login_events to authenticated;
grant select, insert on public.reports to authenticated;
grant insert on public.error_logs to authenticated;
