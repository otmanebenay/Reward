-- Durable, server-only security telemetry for Reward.
-- Raw IP and correlation hashes expire after 90 days; clients cannot read or write this table.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to service_role;

create table if not exists private.security_event_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check (event_type in ('login','logout','app_open','app_foreground','token_refresh')),
  ip_address inet,
  ip_hash text,
  device_hash text not null,
  platform text,
  os_version text,
  app_version text,
  locale text,
  user_agent text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '90 days')
);

create index if not exists security_event_logs_user_created_idx
  on private.security_event_logs (user_id, created_at desc);
create index if not exists security_event_logs_ip_hash_idx
  on private.security_event_logs (ip_hash, created_at desc);
create index if not exists security_event_logs_device_hash_idx
  on private.security_event_logs (device_hash, created_at desc);
create index if not exists security_event_logs_expiry_idx
  on private.security_event_logs (expires_at);

alter table private.security_event_logs enable row level security;
revoke all on table private.security_event_logs from public, anon, authenticated;
grant all on table private.security_event_logs to service_role;
