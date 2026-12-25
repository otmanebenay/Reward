alter table public.app_notification_reads
  add column if not exists dismissed_at timestamptz;

grant select, insert, update on public.app_notification_reads to authenticated;

drop policy if exists "users update own notification receipts" on public.app_notification_reads;
create policy "users update own notification receipts"
on public.app_notification_reads
for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

 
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
