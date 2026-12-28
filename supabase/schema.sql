-- Qadam (ENT / ҰБТ Prep) — Supabase Schema
-- Run this in Supabase SQL Editor after creating your project.

create table if not exists public.user_progress (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  lang text not null default 'ru' check (lang in ('kk', 'ru', 'en')),
  theme text not null default 'light' check (theme in ('light', 'dark')),
  sound boolean not null default true,
  daily_goal integer not null default 5 check (daily_goal between 5 and 30),
  xp integer not null default 0,
  hearts integer not null default 5,
  answered_today integer not null default 0,
  last_active_date text,
  active_dates jsonb not null default '[]'::jsonb,
  completed_lessons jsonb not null default '{}'::jsonb,
  mistakes jsonb not null default '[]'::jsonb,
  bookmarks jsonb not null default '[]'::jsonb,
  last_exam_result jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_progress enable row level security;

create policy "Users can read own progress"
  on public.user_progress
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users can insert own progress"
  on public.user_progress
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users can update own progress"
  on public.user_progress
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Users can delete own progress"
  on public.user_progress
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Optional RPC to allow authenticated users to delete their own account cleanly.
-- Review security carefully before exposing in production.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not authenticated';
  end if;
  delete from public.user_progress where user_id = auth.uid();
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;


revoke all on public.user_progress from public, anon, authenticated;
grant select, insert, update, delete on public.user_progress to authenticated;
