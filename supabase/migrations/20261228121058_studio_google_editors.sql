-- Opt in individual editors by Google provider_id, never by email alone.
-- Remove both their UID grant and provider grant when revoking access.
create table if not exists qadam_private.google_editors (
  provider_id text primary key check (length(provider_id) > 0)
);
alter table qadam_private.google_editors enable row level security;
revoke all on qadam_private.google_editors from public, anon, authenticated;

create or replace function qadam_private.qadam_is_editor() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.qadam_editors where user_id = auth.uid())
  or exists (
    select 1 from auth.identities i
    join qadam_private.google_editors g on g.provider_id = i.provider_id
    join auth.users u on u.id = i.user_id
    where i.user_id = auth.uid() and i.provider = 'google'
      and i.identity_data->>'email_verified' = 'true'
      and u.email_confirmed_at is not null
      and lower(i.identity_data->>'email') = lower(u.email)
  );
$$;
revoke all on function qadam_private.qadam_is_editor() from public, anon;
grant execute on function qadam_private.qadam_is_editor() to authenticated;
