begin;
drop function public.qadam_students();
drop function qadam_private.qadam_students();

create function qadam_private.qadam_students()
returns table(name text, phone text, city text, completed bigint)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not public.qadam_is_editor() then
    raise exception 'Access denied' using errcode='42501';
  end if;
  return query
  select u.raw_user_meta_data->>'full_name', u.raw_user_meta_data->>'contact_phone',
         u.raw_user_meta_data->>'city',
         (select count(*) from jsonb_object_keys(case when jsonb_typeof(p.completed_lessons)='object'
           then p.completed_lessons else '{}'::jsonb end))
  from auth.users u left join public.user_progress p on p.user_id=u.id
  where u.raw_user_meta_data->>'qadam_profile'='true'
  order by u.created_at desc;
end;
$$;

create function public.qadam_students()
returns table(name text, phone text, city text, completed bigint)
language sql stable security invoker set search_path = ''
as $$ select * from qadam_private.qadam_students() $$;

revoke all on function public.qadam_students(), qadam_private.qadam_students() from public, anon;
grant execute on function public.qadam_students(), qadam_private.qadam_students() to authenticated;
commit;
