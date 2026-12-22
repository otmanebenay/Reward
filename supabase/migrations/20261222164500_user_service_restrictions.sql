create table if not exists public.user_service_restrictions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  service_key text not null check (service_key in ('app','tasks','offers','referrals','store','topups','support')),
  reason text not null check (char_length(btrim(reason)) between 5 and 500),
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  revoked_at timestamptz,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  constraint user_service_restrictions_valid_period check (ends_at is null or ends_at > starts_at)
);

create index if not exists user_service_restrictions_active_idx
  on public.user_service_restrictions(user_id, service_key, starts_at, ends_at)
  where revoked_at is null;

alter table public.user_service_restrictions enable row level security;

drop policy if exists "users and admins read service restrictions" on public.user_service_restrictions;
create policy "users and admins read service restrictions"
  on public.user_service_restrictions
  for select
  to authenticated
  using (
    user_id = (select auth.uid())
    or (select private.is_reward_admin())
  );

revoke all on public.user_service_restrictions from anon, authenticated;
grant select on public.user_service_restrictions to authenticated;