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
