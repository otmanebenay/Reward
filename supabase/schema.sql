-- Reward backend foundation for Supabase (PostgreSQL)
-- Apply in a new Supabase project only after reviewing the schema.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique,
  display_name text,
  preferred_language text not null default 'ar' check (preferred_language in ('ar','fr')),
  referral_code text unique not null default upper(substr(replace(gen_random_uuid()::text,'-',''),1,10)),
  referred_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.wallets (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  available_points bigint not null default 0 check (available_points >= 0),
  reserved_points bigint not null default 0 check (reserved_points >= 0),
  updated_at timestamptz not null default now()
);

-- Append-only ledger: do not grant clients insert/update/delete permissions.
create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  points bigint not null check (points <> 0),
  transaction_type text not null check (transaction_type in
    ('task_reward','referral_reward','daily_reward','topup_reserve','topup_refund','admin_adjustment')),
  reference_id uuid,
  description text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  title_ar text not null,
  title_fr text,
  description_ar text,
  description_fr text,
  task_type text not null check (task_type in ('daily','video','survey','offer','challenge')),
  reward_points integer not null check (reward_points > 0),
  is_active boolean not null default false,
  starts_at timestamptz,
  ends_at timestamptz,
  daily_limit integer check (daily_limit is null or daily_limit > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.task_completions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  task_id uuid not null references public.tasks(id),
  provider_reference text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  completed_at timestamptz not null default now(),
  reviewed_at timestamptz,
  unique(user_id, task_id, completed_at)
);

create table if not exists public.topup_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  operator text not null check (operator in ('maroc_telecom','orange','inwi')),
  phone_number text not null,
  amount_mad integer not null check (amount_mad in (5,10,20,30,50,100)),
  points_reserved bigint not null check (points_reserved > 0),
  status text not null default 'pending' check (status in ('pending','processing','completed','rejected','cancelled')),
  admin_note text,
  created_at timestamptz not null default now(),
  processed_at timestamptz
);

create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  inviter_id uuid not null references public.profiles(id),
  invitee_id uuid not null unique references public.profiles(id),
  status text not null default 'pending' check (status in ('pending','qualified','rewarded','rejected')),
  qualified_at timestamptz,
  created_at timestamptz not null default now(),
  check (inviter_id <> invitee_id)
);

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open','in_progress','answered','closed')),
  admin_reply text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','support','finance')),
  created_at timestamptz not null default now()
);

create table if not exists public.app_notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create or replace function public.is_reward_admin()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.admin_roles where user_id = auth.uid()) $$;

create or replace function public.handle_new_reward_user()
returns trigger language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.profiles(id, phone) values (new.id, new.phone)
    on conflict (id) do nothing;
  insert into public.wallets(user_id) values (new.id)
    on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_reward on auth.users;
create trigger on_auth_user_created_reward
  after insert on auth.users
  for each row execute procedure public.handle_new_reward_user();

alter table public.profiles enable row level security;
alter table public.wallets enable row level security;
alter table public.wallet_transactions enable row level security;
alter table public.tasks enable row level security;
alter table public.task_completions enable row level security;
alter table public.topup_requests enable row level security;
alter table public.referrals enable row level security;
alter table public.support_tickets enable row level security;
alter table public.admin_roles enable row level security;
alter table public.app_notifications enable row level security;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles for select
  using (auth.uid() = id or public.is_reward_admin());
drop policy if exists "profile update own" on public.profiles;
create policy "profile update own" on public.profiles for update
  using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "wallet read own or admin" on public.wallets;
create policy "wallet read own or admin" on public.wallets for select
  using (auth.uid() = user_id or public.is_reward_admin());

drop policy if exists "ledger read own or admin" on public.wallet_transactions;
create policy "ledger read own or admin" on public.wallet_transactions for select
  using (auth.uid() = user_id or public.is_reward_admin());

drop policy if exists "active tasks readable" on public.tasks;
create policy "active tasks readable" on public.tasks for select
  using (is_active = true or public.is_reward_admin());

drop policy if exists "completion read own or admin" on public.task_completions;
create policy "completion read own or admin" on public.task_completions for select
  using (auth.uid() = user_id or public.is_reward_admin());
drop policy if exists "user submit task completion" on public.task_completions;
create policy "user submit task completion" on public.task_completions for insert
  with check (auth.uid() = user_id and status = 'pending');

drop policy if exists "topup read own or admin" on public.topup_requests;
create policy "topup read own or admin" on public.topup_requests for select
  using (auth.uid() = user_id or public.is_reward_admin());
drop policy if exists "user create topup request" on public.topup_requests;
create policy "user create topup request" on public.topup_requests for insert
  with check (auth.uid() = user_id and status = 'pending');

drop policy if exists "referral read involved or admin" on public.referrals;
create policy "referral read involved or admin" on public.referrals for select
  using (auth.uid() = inviter_id or auth.uid() = invitee_id or public.is_reward_admin());

drop policy if exists "support read own or admin" on public.support_tickets;
create policy "support read own or admin" on public.support_tickets for select
  using (auth.uid() = user_id or public.is_reward_admin());
drop policy if exists "support create own" on public.support_tickets;
create policy "support create own" on public.support_tickets for insert
  with check (auth.uid() = user_id);

drop policy if exists "admin roles visible to self or owner" on public.admin_roles;
drop policy if exists "admin roles visible to self" on public.admin_roles;
create policy "admin roles visible to self" on public.admin_roles for select
  using (auth.uid() = user_id);

-- Clients may edit only harmless profile fields. Phone and referral identity
-- are managed by trusted server-side code after verification.
revoke update on public.profiles from authenticated;
grant update (display_name, preferred_language) on public.profiles to authenticated;
create policy "admin roles visible to self or owner" on public.admin_roles for select
  using (auth.uid() = user_id or exists(select 1 from public.admin_roles a where a.user_id = auth.uid() and a.role = 'owner'));

drop policy if exists "notifications read own or admin" on public.app_notifications;
create policy "notifications read own or admin" on public.app_notifications for select
  using (user_id is null or auth.uid() = user_id or public.is_reward_admin());
drop policy if exists "notifications update own" on public.app_notifications;
create policy "notifications update own" on public.app_notifications for update
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Important: only trusted server functions using the service role should award,
-- reserve, refund, or adjust points and update wallet balances.
-- Never expose the Supabase service-role key in the Android application.
