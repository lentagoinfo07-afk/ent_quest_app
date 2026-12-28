begin;
-- Only public notification copy, never lesson questions, users or drafts.
create table public.qadam_notifications (
  id bigint generated always as identity primary key,
  kind text not null check (kind in ('motivation','lesson','notice')),
  source text not null,
  kk text, ru text, en text,
  created_at timestamptz not null default now(),
  check (coalesce(kk, ru, en) is not null)
);
alter table public.qadam_notifications enable row level security;
revoke all on public.qadam_notifications from public, anon, authenticated;
grant select on public.qadam_notifications to anon, authenticated;
create policy notification_read on public.qadam_notifications
  for select to anon, authenticated using (true);
create index qadam_notification_source on public.qadam_notifications(source);
create schema if not exists qadam_internal;
revoke all on schema qadam_internal from public, anon, authenticated;

-- Only AFTER triggers on the two editor-controlled tables can emit events.
create function qadam_internal.notify_publication() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  msg text;
  title jsonb;
begin
  if tg_table_name = 'qadam_motivation' then
    insert into public.qadam_notifications(kind,source,kk,ru,en)
    values ('motivation','motivation',
      case when new.kk is distinct from old.kk then new.kk end,
      case when new.ru is distinct from old.ru then new.ru end,
      case when new.en is distinct from old.en then new.en end);
  elsif new.id = 'notice' then
    msg := nullif(trim(new.body->>'text'),'');
    if msg is not distinct from nullif(trim(old.body->>'text'),'') then return new; end if;
    if msg is null then
      delete from public.qadam_notifications where kind='notice';
    else
      insert into public.qadam_notifications(kind,source,kk,ru,en)
        values ('notice','notice',msg,msg,msg);
    end if;
  elsif new.id ~ '^course-[0-9]+$' then
    if new.body->>'hidden' = 'true' then
      delete from public.qadam_notifications where source = new.id;
    elsif tg_op = 'INSERT' and new.body ? 'section'
        and jsonb_typeof(new.body->'questions')='array' and new.body->'questions' <> '[]'::jsonb then
      title := new.body->'title';
      msg := coalesce(nullif(trim(title->>'kk'),''),nullif(trim(title->>'ru'),''),nullif(trim(title->>'en'),''));
      if msg is not null then
        insert into public.qadam_notifications(kind,source,kk,ru,en)
          values ('lesson',new.id,coalesce(nullif(title->>'kk',''),msg),
            coalesce(nullif(title->>'ru',''),msg),coalesce(nullif(title->>'en',''),msg));
      end if;
    end if;
  end if;
  return new;
end $$;
revoke all on function qadam_internal.notify_publication() from public, anon, authenticated;
create trigger motivation_alert after update on public.qadam_motivation
  for each row when (old.* is distinct from new.*)
  execute function qadam_internal.notify_publication();
create trigger publication_alert after insert or update on public.qadam_publications
  for each row execute function qadam_internal.notify_publication();
alter publication supabase_realtime add table public.qadam_notifications;
commit;
