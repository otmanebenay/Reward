alter table public.reward_redemptions
  add column if not exists delivery_details text,
  add column if not exists delivered_at timestamptz;

create or replace function public.admin_process_reward_redemption(
  p_redemption_id uuid,
  p_action text,
  p_admin_note text default null
)
returns void
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_redemption public.reward_redemptions%rowtype;
  v_title text;
  v_role text;
begin
  select ar.role into v_role
  from public.admin_roles ar
  where ar.user_id = auth.uid()
    and ar.role in ('owner','admin','finance');

  if auth.uid() is null or v_role is null then raise exception 'admin_required'; end if;
  if p_action not in ('approve','reject','fulfill') then raise exception 'invalid_action'; end if;
  if p_admin_note is not null and length(p_admin_note) > 2000 then raise exception 'admin_note_too_long'; end if;
  if p_action = 'fulfill' and coalesce(length(btrim(p_admin_note)),0) < 3 then
    raise exception 'delivery_details_required';
  end if;

  select * into v_redemption from public.reward_redemptions where id=p_redemption_id for update;
  if not found then raise exception 'redemption_not_found'; end if;
  select title_ar into v_title from public.reward_catalog where id=v_redemption.reward_id for update;

  if p_action = 'approve' then
    if v_redemption.status <> 'pending' then raise exception 'invalid_redemption_status'; end if;
    update public.wallets
      set reserved_points=reserved_points-v_redemption.points_spent,updated_at=pg_catalog.now()
      where user_id=v_redemption.user_id and reserved_points>=v_redemption.points_spent;
    if not found then raise exception 'reserved_points_inconsistent'; end if;
    insert into public.wallet_transactions(user_id,points,transaction_type,reference_id,description)
      values(v_redemption.user_id,-v_redemption.points_spent,'store_redemption',p_redemption_id,
        'اعتماد استبدال نقاط: ' || coalesce(v_title,'مكافأة'));
    update public.reward_redemptions set status='approved',admin_note=p_admin_note,updated_at=pg_catalog.now()
      where id=p_redemption_id;
  elsif p_action = 'fulfill' then
    if v_redemption.status <> 'approved' then raise exception 'invalid_redemption_status'; end if;
    update public.reward_redemptions
      set status='fulfilled',admin_note=null,delivery_details=btrim(p_admin_note),
          delivered_at=pg_catalog.now(),updated_at=pg_catalog.now()
      where id=p_redemption_id;
  else
    if v_redemption.status <> 'pending' then raise exception 'invalid_redemption_status'; end if;
    update public.wallets
      set reserved_points=reserved_points-v_redemption.points_spent,
          available_points=available_points+v_redemption.points_spent,updated_at=pg_catalog.now()
      where user_id=v_redemption.user_id and reserved_points>=v_redemption.points_spent;
    if not found then raise exception 'reserved_points_inconsistent'; end if;
    update public.reward_redemptions set status='rejected',admin_note=p_admin_note,updated_at=pg_catalog.now()
      where id=p_redemption_id;
    insert into public.wallet_transactions(user_id,points,transaction_type,reference_id,description)
      values(v_redemption.user_id,v_redemption.points_spent,'store_refund',p_redemption_id,
        'إلغاء حجز نقاط طلب استبدال: ' || coalesce(v_title,'مكافأة'));
    update public.reward_catalog
      set stock_quantity=case when stock_quantity is null then null else stock_quantity+1 end,
          updated_at=pg_catalog.now()
      where id=v_redemption.reward_id;
  end if;

  insert into private.admin_audit_logs(actor_user_id,actor_role,action,target_type,target_id,details)
  values(auth.uid(),v_role,'store_redemption.' || p_action,'reward_redemption',p_redemption_id,
    pg_catalog.jsonb_build_object('status_before',v_redemption.status,
      'admin_note',case when p_action='fulfill' then null else p_admin_note end,
      'delivery_details_provided',p_action='fulfill','points',v_redemption.points_spent));
end;
$function$;
revoke all on function public.admin_process_reward_redemption(uuid,text,text) from public, anon;
grant execute on function public.admin_process_reward_redemption(uuid,text,text) to authenticated;