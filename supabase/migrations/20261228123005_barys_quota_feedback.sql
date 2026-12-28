-- Preserve usage counters, authentication and exam locks without capping requests.
create or replace function barys_private.transition(event text)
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
  update barys_private.limits set day_utc = today, day_count = entry.day_count + 1,
    minute_start = entry.minute_start, minute_count = entry.minute_count + 1
    where user_id = uid;
  return 'ok';
end;
$$;
