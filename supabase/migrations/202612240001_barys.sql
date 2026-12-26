create table public.barys_usage (
  account uuid primary key references auth.users(id) on delete cascade,
  day date not null,
  requests integer not null
);
alter table public.barys_usage enable row level security;
revoke all on public.barys_usage from public, anon, authenticated;
grant select, insert, update on public.barys_usage to service_role;

create function public.barys_reserve(account uuid) returns boolean
language sql security invoker set search_path = '' as $$
  with reserved as (
    insert into public.barys_usage as u values ($1,current_date,1)
    on conflict on constraint barys_usage_pkey do update
    set day=current_date, requests=case when u.day=current_date then u.requests+1 else 1 end
    where u.day<>current_date or u.requests<20
    returning 1
  ) select exists(select from reserved)
$$;
revoke execute on function public.barys_reserve(uuid) from public,anon,authenticated;
grant execute on function public.barys_reserve(uuid) to service_role;
