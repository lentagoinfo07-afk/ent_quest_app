-- Run on a migrated test DB as postgres. All records roll back.
begin;
do $$ declare actor uuid:=gen_random_uuid(); k uuid:=gen_random_uuid(); nowid uuid:=gen_random_uuid(); begin
perform set_config('test.actor',actor::text,true);
perform set_config('test.cid',k::text,true);
insert into auth.users(id,created_at,raw_user_meta_data) values(actor,now()-interval '10 days','{"qadam_profile":true,"grade":"9"}');
insert into public.qadam_campaigns(id,title,body,grade,inactive_days,send_at,action,button) values(k,'Test9','9',9,7,now()+interval '1 hour',1,'Test');
if exists(select from public.qadam_mail where campaign_id=k) then raise exception 'premature';end if;
update public.qadam_campaigns set send_at=now() where id=k;
perform qadam_internal.deliver_due();
perform qadam_internal.deliver_due();
if not exists(select from public.qadam_mail where campaign_id=k and user_id=actor) then raise exception 'missing';end if;
insert into public.qadam_campaigns(id,title,body,grade) values(nowid,'Test8','8',8);
if exists(select from public.qadam_mail where campaign_id=nowid and user_id=actor) then raise exception 'wrong grade';end if;
perform set_config('request.jwt.claim.sub',actor::text,true);
perform set_config('request.jwt.claims',jsonb_build_object('sub',actor,'role','authenticated')::text,true);
end $$;
set local role authenticated;
do $$ begin
if (select count(*) from public.qadam_campaigns)<>1 then raise exception 'rls campaign'; end if;
if (select count(*) from public.qadam_mail)<>1 then raise exception 'rls inbox'; end if;
begin
perform public.qadam_campaign_summary(null,null);
raise exception 'leaked summary';
exception when insufficient_privilege then null; end;
begin
insert into public.qadam_campaigns(id,title,body) values(gen_random_uuid(),'Test','Test');
raise exception 'allowed write';
exception when insufficient_privilege then null; end;
end $$;
rollback;
