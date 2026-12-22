create or replace function private.validate_task_condition_rules()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_condition jsonb;
  v_type text;
  v_value integer;
begin
  if new.task_config is null or jsonb_typeof(new.task_config) <> 'object' then
    raise exception 'إعدادات شروط التحدي غير صحيحة';
  end if;

  if new.task_config ? 'conditions' then
    if jsonb_typeof(new.task_config->'conditions') <> 'array'
       or jsonb_array_length(new.task_config->'conditions') < 1
       or jsonb_array_length(new.task_config->'conditions') > 10 then
      raise exception 'يجب تحديد شرط واحد على الأقل وبحد أقصى 10 شروط';
    end if;

    if coalesce(new.task_config->>'condition_logic','all') not in ('all','any') then
      raise exception 'طريقة تجميع الشروط غير صحيحة';
    end if;

    for v_condition in
      select value from jsonb_array_elements(new.task_config->'conditions')
    loop
      if jsonb_typeof(v_condition) <> 'object' then
        raise exception 'صيغة أحد الشروط غير صحيحة';
      end if;
      v_type := v_condition->>'type';
      v_value := coalesce(nullif(v_condition->>'value','')::integer,0);

      if v_type not in ('tasks','referrals','friend_tasks','daily','manual','points','login_streak') then
        raise exception 'نوع شرط غير مدعوم: %', coalesce(v_type,'غير محدد');
      end if;

      if v_type <> 'manual' and v_value <= 0 then
        raise exception 'قيمة كل شرط آلي يجب أن تكون أكبر من صفر';
      end if;

      if v_type in ('referrals','friend_tasks')
         and coalesce(nullif(v_condition->>'friend_count','')::integer,0) <= 0 then
        raise exception 'عدد الأصدقاء المطلوب يجب أن يكون أكبر من صفر';
      end if;

      if v_type = 'manual'
         and coalesce(v_condition->>'proof_method','admin_review') not in ('admin_review','image','url') then
        raise exception 'طريقة الإثبات اليدوي غير صحيحة';
      end if;
    end loop;
  end if;

  return new;
end;
$$;

drop trigger if exists validate_task_condition_rules on public.tasks;
create trigger validate_task_condition_rules
before insert or update of task_config on public.tasks
for each row execute function private.validate_task_condition_rules();

revoke all on function private.validate_task_condition_rules() from public, anon, authenticated;
