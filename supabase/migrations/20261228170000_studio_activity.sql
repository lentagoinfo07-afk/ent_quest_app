begin;
create or replace function qadam_private.qadam_activity()
returns table(day date, registrations bigint, participants bigint, answers bigint)
language plpgsql stable security definer set search_path=''
as $$
begin
  if not public.qadam_is_editor() then
    raise exception 'Access denied' using errcode='42501';
  end if;
  return query
  with dates as (
    select (now() at time zone 'Asia/Almaty')::date - n as d from generate_series(0,29) n
  ), signups as (
    select (u.created_at at time zone 'Asia/Almaty')::date as d, count(*) as total
    from auth.users u where u.created_at >= now()-interval '31 days'
    and u.raw_user_meta_data->>'qadam_profile'='true' group by 1
  ), counts as (
    select t.d, case when v.value ~ '^[0-9]{1,8}$' then v.value::integer else 0 end as cnt
    from public.user_progress p cross join dates t
    cross join lateral (select p.learning_state->'dailyAnswers'->>t.d::text as value) v
    where (p.learning_state->'dailyAnswers') ? t.d::text
  )
  select t.d, coalesce(s.total,0), count(*) filter(where c.cnt>0), coalesce(sum(c.cnt),0)
  from dates t left join signups s on s.d=t.d left join counts c on c.d=t.d
  group by t.d,s.total order by t.d;
end;
$$;
create or replace function public.qadam_activity()
returns table(day date, registrations bigint, participants bigint, answers bigint)
language sql stable security invoker set search_path=''
as $$ select * from qadam_private.qadam_activity() $$;
revoke all on function public.qadam_activity(), qadam_private.qadam_activity() from public, anon;
grant execute on function public.qadam_activity(), qadam_private.qadam_activity() to authenticated;
commit;
