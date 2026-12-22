create or replace function private.submit_task_completion(p_task_id uuid)
returns table(completion_id uuid, completion_status text, reward_points integer)
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_user_id uuid := auth.uid();
  v_task public.tasks%rowtype;
  v_existing_count integer;
  v_limit integer;
  v_status text;
  v_completion_id uuid;
  v_today_start timestamptz;
begin
  if v_user_id is null then raise exception 'authentication_required' using errcode='28000'; end if;
  if p_task_id is null then raise exception 'invalid_task_id' using errcode='22023'; end if;

  if exists (
    select 1 from public.user_service_restrictions r
    where r.user_id = v_user_id
      and r.service_key in ('app','tasks')
      and r.revoked_at is null
      and r.starts_at <= pg_catalog.now()
      and (r.ends_at is null or r.ends_at > pg_catalog.now())
  ) then
    raise exception 'service_restricted' using errcode='42501';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text || ':' || p_task_id::text,0)
  );

  select t.* into v_task from public.tasks t
  where t.id=p_task_id and t.is_active=true
    and (t.starts_at is null or t.starts_at<=pg_catalog.now())
    and (t.ends_at is null or t.ends_at>pg_catalog.now())
  for share;
  if not found then raise exception 'task_not_available' using errcode='P0002'; end if;

  if v_task.max_participants is not null
     and not exists(select 1 from public.task_completions c where c.task_id=p_task_id and c.user_id=v_user_id) then
    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended('task-participants:' || p_task_id::text,0)
    );
    select count(distinct c.user_id)::integer into v_existing_count
    from public.task_completions c where c.task_id=p_task_id;
    if v_existing_count >= v_task.max_participants then
      raise exception 'task_not_available' using errcode='P0002';
    end if;
  end if;

  v_today_start := (
    pg_catalog.date_trunc('day',pg_catalog.now() at time zone 'Africa/Casablanca')
    at time zone 'Africa/Casablanca'
  );

  if v_task.task_type='offer' then
    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended(v_user_id::text || ':daily-offer-cap',0)
    );
    select count(*)::integer into v_existing_count
    from public.task_completions c
    join public.tasks t on t.id=c.task_id
    where c.user_id=v_user_id and t.task_type='offer'
      and c.status in ('pending','approved') and c.completed_at>=v_today_start;
    if v_existing_count>=5 then raise exception 'وصلت إلى الحد اليومي وهو 5 عروض' using errcode='23505'; end if;
  end if;

  v_limit := case when v_task.task_type='daily' then coalesce(v_task.daily_limit,1) else 1 end;
  if v_task.task_type='daily' then
    select count(*)::integer into v_existing_count from public.task_completions c
    where c.user_id=v_user_id and c.task_id=p_task_id
      and c.status in ('pending','approved') and c.completed_at>=v_today_start;
  else
    select count(*)::integer into v_existing_count from public.task_completions c
    where c.user_id=v_user_id and c.task_id=p_task_id
      and c.status in ('pending','approved');
  end if;
  if v_existing_count>=v_limit then raise exception 'task_limit_reached' using errcode='23505'; end if;

  v_status := case when v_task.task_type='daily' then 'approved' else 'pending' end;
  insert into public.task_completions(user_id,task_id,status,reviewed_at)
  values(v_user_id,p_task_id,v_status,case when v_status='approved' then pg_catalog.now() else null end)
  returning id into v_completion_id;
  return query select v_completion_id,v_status,v_task.reward_points;
end;
$function$;

create or replace function public.redeem_reward(p_reward_id uuid)
returns uuid
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_user_id uuid:=auth.uid();
  v_reward public.reward_catalog%rowtype;
  v_wallet public.wallets%rowtype;
  v_redemption_id uuid;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;

  if exists (
    select 1 from public.user_service_restrictions r
    where r.user_id = v_user_id
      and r.service_key in ('app','store')
      and r.revoked_at is null
      and r.starts_at <= pg_catalog.now()
      and (r.ends_at is null or r.ends_at > pg_catalog.now())
  ) then
    raise exception 'service_restricted' using errcode='42501';
  end if;

  if not exists(select 1 from public.reward_store_settings s where s.id=1 and s.store_enabled=true) then
    raise exception 'store_closed';
  end if;
  select r.* into v_reward
  from public.reward_catalog r
  join public.reward_store_categories c on c.category_key=r.category and c.is_enabled=true
  where r.id=p_reward_id and r.is_active=true
    and r.product_kind='digital' and r.delivery_mode='manual'
  for update of r;
  if not found then raise exception 'reward_unavailable'; end if;
  if v_reward.stock_quantity is not null and v_reward.stock_quantity<=0 then
    raise exception 'reward_out_of_stock';
  end if;
  select * into v_wallet from public.wallets where user_id=v_user_id for update;
  if not found then raise exception 'wallet_not_found'; end if;
  if v_wallet.available_points<v_reward.points_cost then raise exception 'insufficient_points'; end if;
  update public.wallets
  set available_points=available_points-v_reward.points_cost,
      reserved_points=reserved_points+v_reward.points_cost,updated_at=pg_catalog.now()
  where user_id=v_user_id;
  if v_reward.stock_quantity is not null then
    update public.reward_catalog set stock_quantity=stock_quantity-1,updated_at=pg_catalog.now()
    where id=p_reward_id;
  end if;
  insert into public.reward_redemptions(user_id,reward_id,points_spent,status)
  values(v_user_id,p_reward_id,v_reward.points_cost,'pending')
  returning id into v_redemption_id;
  return v_redemption_id;
end;
$function$;
