-- Apply after schema.sql. Only database owners manage the editor allowlist.
begin;
create table public.qadam_editors (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.qadam_editors enable row level security;
revoke all on public.qadam_editors from public, anon, authenticated;

create function public.qadam_is_editor() returns boolean
language sql stable security definer set search_path = ''
as $$
 select exists(select 1 from public.qadam_editors e where e.user_id = auth.uid());
$$;
revoke all on function public.qadam_is_editor() from public, anon;
grant execute on function public.qadam_is_editor() to authenticated;

create table public.qadam_publications (
  id text primary key check (length(id) between 1 and 120),
  body jsonb not null check (jsonb_typeof(body)='object')
);
alter table public.qadam_publications enable row level security;
revoke all on public.qadam_publications from public, anon, authenticated;
grant select, insert, update on public.qadam_publications to authenticated;
create policy qadam_read on public.qadam_publications for select to authenticated using (true);
create policy qadam_create on public.qadam_publications for insert to authenticated
 with check (public.qadam_is_editor());
create policy qadam_edit on public.qadam_publications for update to authenticated
 using (public.qadam_is_editor()) with check (public.qadam_is_editor());

create function public.qadam_students()
returns table(name text, phone text, city text, grade text, completed bigint)
language plpgsql stable security definer set search_path = ''
as $$
begin
 if not public.qadam_is_editor() then
   raise exception 'Access denied' using errcode='42501';
 end if;
 return query
 select u.raw_user_meta_data->>'full_name', u.raw_user_meta_data->>'contact_phone',
        u.raw_user_meta_data->>'city',u.raw_user_meta_data->>'grade',
        (select count(*) from jsonb_object_keys(case when jsonb_typeof(p.completed_lessons)='object'
          then p.completed_lessons else '{}'::jsonb end))
 from auth.users u left join public.user_progress p on p.user_id=u.id
 where u.raw_user_meta_data->>'qadam_profile'='true'
 order by u.created_at desc;
end;
$$;
revoke all on function public.qadam_students() from public, anon;
grant execute on function public.qadam_students() to authenticated;
commit;
