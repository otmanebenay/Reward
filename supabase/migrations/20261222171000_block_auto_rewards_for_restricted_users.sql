do $block$
declare
  v_definition text;
  v_updated text;
begin
  select pg_catalog.pg_get_functiondef(p.oid)
    into v_definition
  from pg_catalog.pg_proc p
  join pg_catalog.pg_namespace n on n.oid=p.pronamespace
  where n.nspname='private' and p.proname='evaluate_reward_task_progress'
    and pg_catalog.pg_get_function_identity_arguments(p.oid)='p_user_id uuid';

  if position('user_service_restrictions' in v_definition)=0 then
    v_updated := replace(
      v_definition,
      'if p_user_id is null then return; end if;',
      $replacement$
      if p_user_id is null then return; end if;
      if exists (
        select 1 from public.user_service_restrictions r
        where r.user_id=p_user_id and r.service_key in ('app','tasks')
          and r.revoked_at is null and r.starts_at<=pg_catalog.now()
          and (r.ends_at is null or r.ends_at>pg_catalog.now())
      ) then return; end if;
      $replacement$
    );
    if v_updated = v_definition then raise exception 'Could not add task restriction guard'; end if;
    execute v_updated;

    select pg_catalog.pg_get_functiondef(p.oid)
      into v_definition
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid=p.pronamespace
    where n.nspname='private' and p.proname='evaluate_reward_task_progress'
      and pg_catalog.pg_get_function_identity_arguments(p.oid)='p_user_id uuid';
  end if;

  if position('service_key in (''app'',''referrals'')' in v_definition)=0 then
    v_updated := replace(
      v_definition,
      $needle$and t.task_config->>'condition_type' in ('tasks','referrals','friend_tasks','daily')$needle$,
      $replacement$
        and t.task_config->>'condition_type' in ('tasks','referrals','friend_tasks','daily')
        and not (
          t.task_config->>'condition_type' in ('referrals','friend_tasks')
          and exists (
            select 1 from public.user_service_restrictions r
            where r.user_id=p_user_id and r.service_key in ('app','referrals')
              and r.revoked_at is null and r.starts_at<=pg_catalog.now()
              and (r.ends_at is null or r.ends_at>pg_catalog.now())
          )
        )
      $replacement$
    );
    if v_updated = v_definition then raise exception 'Could not add referral challenge restriction guard'; end if;
    execute v_updated;
  end if;

  select pg_catalog.pg_get_functiondef(p.oid)
    into v_definition
  from pg_catalog.pg_proc p
  join pg_catalog.pg_namespace n on n.oid=p.pronamespace
  where n.nspname='private' and p.proname='award_referral_after_first_approved_task';

  if position('user_service_restrictions' in v_definition)=0 then
    v_updated := replace(
      v_definition,
      $needle$if new.status <> 'approved' then
      return new;
    end if;$needle$,
      $replacement$
      if new.status <> 'approved' then
        return new;
      end if;
      if exists (
        select 1
        from public.referrals r
        join public.user_service_restrictions x
          on x.user_id in (r.inviter_id, r.invitee_id)
        where r.invitee_id=new.user_id
          and r.status='pending'
          and x.service_key in ('app','referrals')
          and x.revoked_at is null
          and x.starts_at<=pg_catalog.now()
          and (x.ends_at is null or x.ends_at>pg_catalog.now())
      ) then
        return new;
      end if;
      $replacement$
    );
    if v_updated = v_definition then raise exception 'Could not add referral restriction guard'; end if;
    execute v_updated;
  end if;
end
$block$;