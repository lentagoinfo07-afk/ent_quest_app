alter table public.user_progress add column learning_state jsonb not null default '{}'::jsonb
  check (jsonb_typeof(learning_state) = 'object');

-- Keep privileged code outside the exposed API schema.
create schema qadam_private;
revoke all on schema qadam_private from public, anon, authenticated;
grant usage on schema qadam_private to authenticated;
alter function public.qadam_is_editor() set schema qadam_private;
alter function public.qadam_students() set schema qadam_private;
alter function public.delete_my_account() set schema qadam_private;

create function public.qadam_is_editor() returns boolean
language sql stable security invoker set search_path = ''
as $$ select qadam_private.qadam_is_editor() $$;

create function public.qadam_students()
returns table(name text, phone text, city text, grade text, completed bigint)
language sql stable security invoker set search_path = ''
as $$ select * from qadam_private.qadam_students() $$;

create function public.delete_my_account() returns void
language sql security invoker set search_path = ''
as $$ select qadam_private.delete_my_account() $$;

revoke all on function public.qadam_is_editor(), public.qadam_students(), public.delete_my_account() from public, anon;
grant execute on function public.qadam_is_editor(), public.qadam_students(), public.delete_my_account() to authenticated;
