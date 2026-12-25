-- Keep the counters out of the Data API. Every operation targets auth.uid().
create schema if not exists barys_private;
revoke all on schema barys_private from public, anon, authenticated;
grant usage on schema barys_private to authenticated;

create table barys_private.limits (
  user_id uuid primary key references auth.users(id) on delete cascade,
  day_utc date,
  day_count integer not null default 0,
  minute_start timestamptz,
  minute_count integer not null default 0,
  mock_until timestamptz
);
alter table barys_private.limits enable row level security;
revoke all on barys_private.limits from public, anon, authenticated;

-- The private owner function can lock a row without granting clients direct
-- write access. Authenticated users cannot change the subject or reset counts.
create function barys_private.transition(event text)
returns text language plpgsql security definer set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  entry barys_private.limits%rowtype;
  tick timestamptz;
  today date;
begin
  if uid is null or coalesce((auth.jwt()->>'is_anonymous')::boolean, false) then
    raise exception 'Sign in required' using errcode = '42501';
  end if;
  insert into barys_private.limits(user_id) values(uid) on conflict do nothing;
  select * into strict entry from barys_private.limits where user_id = uid for update;
  tick := clock_timestamp();
  today := (tick at time zone 'UTC')::date;

  if event = 'begin' then
    update barys_private.limits set mock_until = tick + interval '45 minutes'
      where user_id = uid;
    return 'locked';
  elsif event = 'end' then
    update barys_private.limits set mock_until = null where user_id = uid;
    return 'ok';
  elsif entry.mock_until > tick then
    return 'locked';
  elsif event = 'check' then
    return 'ok';
  elsif event is distinct from 'reserve' then
    raise exception 'Unknown action';
  end if;

  if entry.day_utc is distinct from today then
    entry.day_count := 0;
  end if;
  if entry.minute_start is null or entry.minute_start + interval '1 minute' <= tick then
    entry.minute_start := tick;
    entry.minute_count := 0;
  end if;
  if entry.day_count >= 20 or entry.minute_count >= 5 then
    return 'limited';
  end if;
  update barys_private.limits set day_utc = today, day_count = entry.day_count + 1,
    minute_start = entry.minute_start, minute_count = entry.minute_count + 1
    where user_id = uid;
  return 'ok';
end;
$$;
revoke all on function barys_private.transition(text) from public, anon;
grant execute on function barys_private.transition(text) to authenticated;

create function public.barys_begin_mock()
returns text language sql security invoker set search_path = ''
as $$ select barys_private.transition('begin') $$;

create function public.barys_end_mock()
returns text language sql security invoker set search_path = ''
as $$ select barys_private.transition('end') $$;

create function public.barys_reserve()
returns text language sql security invoker set search_path = ''
as $$ select barys_private.transition('reserve') $$;

create function public.barys_check()
returns text language sql security invoker set search_path = ''
as $$ select barys_private.transition('check') $$;

revoke all on function public.barys_begin_mock(), public.barys_end_mock(),
  public.barys_reserve(), public.barys_check() from public, anon;
grant execute on function public.barys_begin_mock(), public.barys_end_mock(),
  public.barys_reserve(), public.barys_check() to authenticated;
