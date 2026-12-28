-- No message leaves the transaction. Only generated fixture IDs are used.
begin;
do $$
declare
  editor uuid:=gen_random_uuid();
  reader uuid:=gen_random_uuid();
  sent uuid:=gen_random_uuid();
  scheduled uuid:=gen_random_uuid();
begin
  insert into auth.users(id,created_at,raw_user_meta_data)
  values (editor,now(),'{}'), (reader,now(),'{"qadam_profile":true}');
  insert into public.qadam_editors(user_id) values(editor);
  insert into public.qadam_campaigns(id,title,body,send_at) values
    (sent,'Delete test','Temporary',now()),
    (scheduled,'Schedule test','Temporary',now()+interval '1 day');
  perform set_config('test.editor',editor::text,true);
  perform set_config('test.sent',sent::text,true);
  perform set_config('test.scheduled',scheduled::text,true);
  perform set_config('request.jwt.claim.sub',reader::text,true);
end $$;
set local role authenticated;
do $$
declare
  sent uuid:=current_setting('test.sent')::uuid;
  scheduled uuid:=current_setting('test.scheduled')::uuid;
begin
  if not exists(select from public.qadam_mail where campaign_id=sent) then raise exception 'missing fixture'; end if;
  delete from public.qadam_campaigns where id=sent;
  if found then raise exception 'reader deleted campaign'; end if;
  perform set_config('request.jwt.claim.sub',current_setting('test.editor'),true);
  delete from public.qadam_campaigns where id=sent and sent_at is null;
  if found then raise exception 'schedule race'; end if;
  delete from public.qadam_campaigns where id=sent;
  if not found then raise exception 'editor deletion failed'; end if;
  delete from public.qadam_campaigns where id=scheduled and sent_at is null;
  if not found then raise exception 'scheduled deletion failed'; end if;
end $$;
reset role;
do $$ begin
  if exists(select from public.qadam_mail where campaign_id=current_setting('test.sent')::uuid)
  then raise exception 'mail remains'; end if;
end $$;
rollback;
