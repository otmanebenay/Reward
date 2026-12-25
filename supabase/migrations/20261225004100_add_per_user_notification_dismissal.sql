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
