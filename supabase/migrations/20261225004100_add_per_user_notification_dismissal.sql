alter table public.app_notification_reads
  add column if not exists dismissed_at timestamptz;

grant select, insert, update on public.app_notification_reads to authenticated;

drop policy if exists "users insert own notification receipts" on public.app_notification_reads;
create policy "users insert own notification receipts"
on public.app_notification_reads
for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.app_notifications n
    where n.id = notification_id
      and (n.user_id is null or n.user_id = (select auth.uid()))
  )
);

drop policy if exists "users update own notification receipts" on public.app_notification_reads;
create policy "users update own notification receipts"
on public.app_notification_reads
for update
to authenticated
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.app_notifications n
    where n.id = notification_id
      and (n.user_id is null or n.user_id = (select auth.uid()))
  )
)
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.app_notifications n
    where n.id = notification_id
      and (n.user_id is null or n.user_id = (select auth.uid()))
  )
);


create or replace function private.get_my_account_security_status()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $function$
  select coalesce(
    (
      select pg_catalog.jsonb_build_object(
        'account_status',
          case when c.account_status='blocked' and c.blocked_until is not null
            and c.blocked_until<=pg_catalog.now() then 'active' else c.account_status end,
        'blocked_at', c.blocked_at,
        'blocked_until', c.blocked_until,
        'block_reason', c.block_reason,
        'wallet_frozen', c.wallet_frozen,
        'wallet_freeze_reason', c.wallet_freeze_reason
      )
      from public.user_admin_controls c
      where c.user_id=auth.uid()
    ),
    pg_catalog.jsonb_build_object(
      'account_status','active',
      'blocked_at',null,
      'blocked_until',null,
      'block_reason',null,
      'wallet_frozen',false,
      'wallet_freeze_reason',null
    )
  )
  where auth.uid() is not null;
$function$;

create or replace function private.user_can_access_services(p_service_keys text[])
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := auth.uid();
  v_keys text[] := coalesce(p_service_keys, '{}'::text[]);
begin
  if v_user_id is null then return false; end if;
  if exists (
    select 1 from public.user_admin_controls c
    where c.user_id = v_user_id and c.account_status = 'deleted'
  ) then return false; end if;
  if v_keys = array['support']::text[] then return true; end if;
  if exists (
    select 1 from public.user_admin_controls c
    where c.user_id = v_user_id and c.account_status = 'blocked'
      and (c.blocked_until is null or c.blocked_until > pg_catalog.now())
  ) then return false; end if;
  if exists (
    select 1
    from pg_catalog.unnest(v_keys) as requested(service_key)
    where requested.service_key = any(array['offerwall','cpx_research','cpalead','tplayad']::text[])
      and not exists (
        select 1 from public.offer_provider_settings s
        where s.provider_key = requested.service_key and s.is_enabled = true
      )
  ) then return false; end if;
  if v_keys && array[
    'wallet','withdrawals','topups','store','store:mobile_topup','store:game_topup',
    'store:gift_card','store:voucher','store:subscription','store:other'
  ]::text[]
  and exists (
    select 1 from public.user_admin_controls c
    where c.user_id = v_user_id and c.wallet_frozen = true
  ) then return false; end if;
  if exists (
    select 1 from public.user_service_restrictions r
    where r.user_id = v_user_id and r.service_key <> 'support'
      and (
        (r.service_key = 'app' and pg_catalog.cardinality(v_keys) > 0)
        or r.service_key = any(v_keys)
        or (r.service_key = 'offers' and v_keys && array['offerwall','cpx_research','cpalead','tplayad']::text[])
        or (r.service_key = 'surveys' and 'cpx_research' = any(v_keys))
        or (r.service_key = 'store' and exists (
          select 1 from pg_catalog.unnest(v_keys) as requested(service_key)
          where requested.service_key like 'store:%'
        ))
        or (r.service_key = 'topups' and 'store:mobile_topup' = any(v_keys))
        or (r.service_key = 'wallet' and v_keys && array['withdrawals','topups','store:mobile_topup']::text[])
        or (r.service_key = 'withdrawals' and 'wallet' = any(v_keys))
      )
      and r.revoked_at is null and r.starts_at <= pg_catalog.now()
      and (r.ends_at is null or r.ends_at > pg_catalog.now())
  ) then return false; end if;
  return true;
end;
$function$;
