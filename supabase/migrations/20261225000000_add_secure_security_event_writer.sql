create or replace function public.record_security_event(
  p_user_id uuid, p_event_type text, p_ip_address inet, p_ip_hash text,
  p_device_hash text, p_platform text, p_os_version text, p_app_version text,
  p_locale text, p_user_agent text
)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if p_event_type not in ('login','logout','app_open','app_foreground','token_refresh') then
    raise exception 'invalid_event_type';
  end if;
  delete from private.security_event_logs where expires_at < pg_catalog.now();
  insert into private.security_event_logs (
    user_id, event_type, ip_address, ip_hash, device_hash, platform, os_version,
    app_version, locale, user_agent, metadata, expires_at
  ) values (
    p_user_id, p_event_type, p_ip_address, p_ip_hash, p_device_hash, p_platform,
    p_os_version, p_app_version, p_locale, p_user_agent, '{}'::jsonb,
    pg_catalog.now() + interval '90 days'
  );
end;
$$;
revoke all on function public.record_security_event(uuid,text,inet,text,text,text,text,text,text,text) from public, anon, authenticated;
grant execute on function public.record_security_event(uuid,text,inet,text,text,text,text,text,text,text) to service_role;
