-- Identity document retention: keep review metadata, delete private ID images 90 days after a final decision.
create extension if not exists pg_cron;
create extension if not exists pg_net;

alter table public.id_verification_requests
  add column if not exists images_deleted_at timestamptz;

create or replace function public.verify_identity_cleanup_token(p_token text)
returns boolean
language sql
security definer
set search_path = ''
as $function$
  select coalesce(
    p_token <> ''
    and p_token = (
      select decrypted_secret
      from vault.decrypted_secrets
      where name = 'identity_cleanup_token'
      limit 1
    ),
    false
  );
$function$;

revoke all on function public.verify_identity_cleanup_token(text) from public, anon, authenticated;
grant execute on function public.verify_identity_cleanup_token(text) to service_role;

do $block$
begin
  if not exists (select 1 from vault.secrets where name = 'identity_cleanup_token') then
    perform vault.create_secret(
      encode(extensions.gen_random_bytes(32), 'hex'),
      'identity_cleanup_token',
      'Private token for scheduled deletion of expired Reward identity document files'
    );
  end if;
  if not exists (select 1 from vault.secrets where name = 'reward_project_url') then
    perform vault.create_secret(
      'https://bfehvjgegfomcosspueo.supabase.co',
      'reward_project_url',
      'Reward Supabase project URL for scheduled maintenance'
    );
  end if;
  if not exists (select 1 from vault.secrets where name = 'reward_publishable_key') then
    perform vault.create_secret(
      'sb_publishable_hjhicr61SMBvqKfVaB4oFg_i70pmsKS',
      'reward_publishable_key',
      'Reward public API key for scheduled Edge Function routing'
    );
  end if;
end
$block$;

do $schedule$
begin
  if exists (select 1 from cron.job where jobname = 'reward-identity-document-retention') then
    perform cron.unschedule(jobid)
    from cron.job
    where jobname = 'reward-identity-document-retention';
  end if;
  perform cron.schedule(
    'reward-identity-document-retention',
    '15 3 * * *',
    $job$
      select net.http_post(
        url := (select decrypted_secret from vault.decrypted_secrets where name = 'reward_project_url')
               || '/functions/v1/identity-document-retention',
        headers := jsonb_build_object(
          'Content-Type', 'application/json',
          'apikey', (select decrypted_secret from vault.decrypted_secrets where name = 'reward_publishable_key'),
          'x-cleanup-token', (select decrypted_secret from vault.decrypted_secrets where name = 'identity_cleanup_token')
        ),
        body := jsonb_build_object('triggered_at', now())
      );
    $job$
  );
end
$schedule$;

grant select, update on public.id_verification_requests to service_role;

create or replace function private.invoke_identity_document_retention_cleanup()
returns bigint
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_request_id bigint;
begin
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'reward_project_url')
           || '/functions/v1/identity-document-retention',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'apikey', (select decrypted_secret from vault.decrypted_secrets where name = 'reward_publishable_key'),
      'x-cleanup-token', (select decrypted_secret from vault.decrypted_secrets where name = 'identity_cleanup_token')
    ),
    body := jsonb_build_object('triggered_at', pg_catalog.now())
  ) into v_request_id;
  return v_request_id;
end;
$function$;
revoke all on function private.invoke_identity_document_retention_cleanup() from public, anon, authenticated;
grant execute on function private.invoke_identity_document_retention_cleanup() to service_role;
