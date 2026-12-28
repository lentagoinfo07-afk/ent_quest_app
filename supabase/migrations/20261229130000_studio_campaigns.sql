begin;
create extension if not exists pg_cron;
create table public.qadam_campaigns (
  id uuid primary key,
  title text not null check (length(trim(title)) between 1 and 80),
  body text not null check (length(trim(body)) between 1 and 600),
  grade smallint check (grade between 1 and 11),
  inactive_days smallint check (inactive_days in (7,14,30)),
  image_path text check (image_path = id::text || '.jpg' or image_path = id::text || '.png' or image_path = id::text || '.webp'),
  action smallint check (action between 0 and 4),
  button text,
  check ((action is null and button is null) or
    (action is not null and button is not null and length(trim(button)) between 1 and 36)),
  send_at timestamptz not null default now(),
  sent_at timestamptz,
  cancelled boolean not null default false,
  recipients integer not null default 0
);
create index qadam_due on public.qadam_campaigns(send_at) where sent_at is null and not cancelled;
create table public.qadam_mail (
  user_id uuid not null references auth.users on delete cascade,
  campaign_id uuid not null references public.qadam_campaigns on delete cascade,
  delivered_at timestamptz not null default now(),
  opened boolean not null default false,
  primary key (user_id,campaign_id)
);
create index qadam_mail_recent on public.qadam_mail(user_id,delivered_at desc);
create index qadam_mail_stats on public.qadam_mail(campaign_id,opened);
alter table public.qadam_campaigns enable row level security;
alter table public.qadam_mail enable row level security;
revoke all on public.qadam_campaigns,public.qadam_mail from public,anon,authenticated;
grant select on public.qadam_campaigns,public.qadam_mail to authenticated;
grant insert (id,title,body,grade,inactive_days,image_path,action,button,send_at),
  update(cancelled) on public.qadam_campaigns to authenticated;
grant update(opened) on public.qadam_mail to authenticated;
create policy own_mail on public.qadam_mail for select to authenticated
  using (user_id=(select auth.uid()));
create policy open_mail on public.qadam_mail for update to authenticated
  using (user_id=(select auth.uid())) with check (opened and user_id=(select auth.uid()));
create policy campaign_read on public.qadam_campaigns for select to authenticated
  using ((select public.qadam_is_editor()) or id in (select campaign_id from public.qadam_mail where user_id=(select auth.uid())));
create policy campaign_create on public.qadam_campaigns for insert to authenticated
  with check ((select public.qadam_is_editor()));
create policy campaign_cancel on public.qadam_campaigns for update to authenticated
  using ((select public.qadam_is_editor()) and sent_at is null and not cancelled)
  with check ((select public.qadam_is_editor()) and cancelled and sent_at is null);

-- Grade is an optional audience preference, never a permission or role.
create function qadam_internal.audience(g smallint,d smallint) returns setof uuid
language sql stable set search_path='' as $$
  select u.id from auth.users u left join public.user_progress p on p.user_id=u.id
  where u.raw_user_meta_data->>'qadam_profile'='true'
    and (g is null or u.raw_user_meta_data->>'grade'=g::text)
    and (d is null or (
      u.created_at <= now()-make_interval(days=>d)
      and coalesce(p.last_active_date,'') <= ((now() at time zone 'Asia/Almaty')::date-d)::text
    ));
$$;
create function qadam_internal.deliver_due() returns void
language plpgsql security definer set search_path='' as $$
declare c public.qadam_campaigns; n integer;
begin
  for c in select * from public.qadam_campaigns where not cancelled and sent_at is null
    and send_at<=now() order by send_at limit 50 for update skip locked
  loop
    insert into public.qadam_mail(user_id,campaign_id)
      select uid,c.id from qadam_internal.audience(c.grade,c.inactive_days) uid
      on conflict do nothing;
    get diagnostics n = row_count;
    update public.qadam_campaigns set recipients=n,sent_at=now() where id=c.id;
  end loop;
end $$;
create function qadam_internal.send_now() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  perform qadam_internal.deliver_due();
  return new;
end $$;
revoke all on function qadam_internal.audience(smallint,smallint), qadam_internal.deliver_due(),qadam_internal.send_now() from public,anon,authenticated;
create trigger send_now after insert on public.qadam_campaigns
  for each row when (new.send_at<=now()) execute function qadam_internal.send_now();
select cron.schedule('qadam-campaign-delivery','* * * * *','select qadam_internal.deliver_due()');
alter publication supabase_realtime add table public.qadam_mail;

create function qadam_private.campaign_summary(g smallint,d smallint) returns jsonb
language plpgsql security definer stable set search_path='' as $$
begin
  if not public.qadam_is_editor() then raise insufficient_privilege; end if;
  return jsonb_build_object('total',(select count(*) from qadam_internal.audience(g,d)),
    'history',coalesce((select jsonb_agg(to_jsonb(h) order by h.send_at desc) from (
      select c.id,c.title,c.grade,c.inactive_days,c.send_at,c.sent_at,c.cancelled,c.recipients,
       (select count(*) from public.qadam_mail m where m.campaign_id=c.id and m.opened) as opens
       from public.qadam_campaigns c order by c.send_at desc limit 100) h),'[]'::jsonb));
end $$;
create function public.qadam_campaign_summary(g smallint,d smallint) returns jsonb
language sql security invoker stable set search_path='' as $$ select qadam_private.campaign_summary(g,d) $$;
revoke all on function qadam_private.campaign_summary(smallint,smallint),public.qadam_campaign_summary(smallint,smallint) from public,anon;
grant execute on function qadam_private.campaign_summary(smallint,smallint),public.qadam_campaign_summary(smallint,smallint) to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('qadam-news','qadam-news',false,3145728,array['image/png','image/jpeg','image/webp']);
create policy news_images_insert on storage.objects for insert to authenticated
  with check(bucket_id='qadam-news' and (select public.qadam_is_editor()));
create policy news_images_read on storage.objects for select to authenticated
  using(bucket_id='qadam-news' and ((select public.qadam_is_editor()) or
    name in (select image_path from public.qadam_campaigns where image_path is not null)));

-- Keep previous students API intact for older Studio clients.
create function qadam_private.student_grades() returns table(name text,phone text,city text,completed bigint,grade text)
language plpgsql stable security definer set search_path='' as $$
begin
  if not public.qadam_is_editor() then raise insufficient_privilege; end if;
  return query select u.raw_user_meta_data->>'full_name',u.raw_user_meta_data->>'contact_phone',
    u.raw_user_meta_data->>'city',
    (select count(*) from jsonb_object_keys(case when jsonb_typeof(p.completed_lessons)='object' then p.completed_lessons else '{}'::jsonb end)),
    case when u.raw_user_meta_data->>'grade' ~ '^([1-9]|10|11)$' then u.raw_user_meta_data->>'grade' end
    from auth.users u left join public.user_progress p on p.user_id=u.id
    where u.raw_user_meta_data->>'qadam_profile'='true' order by u.created_at desc;
end $$;
create function public.qadam_student_grades() returns table(name text,phone text,city text,completed bigint,grade text)
language sql stable security invoker set search_path='' as $$select * from qadam_private.student_grades()$$;
revoke all on function qadam_private.student_grades(),public.qadam_student_grades() from public,anon;
grant execute on function qadam_private.student_grades(),public.qadam_student_grades() to authenticated;
commit;
