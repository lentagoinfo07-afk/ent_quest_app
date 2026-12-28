create table public.qadam_motivation (
  id smallint primary key check (id = 1),
  kk text not null check (char_length(btrim(kk)) between 1 and 180),
  ru text not null check (char_length(btrim(ru)) between 1 and 180),
  en text not null check (char_length(btrim(en)) between 1 and 180)
);
alter table public.qadam_motivation enable row level security;
revoke all on public.qadam_motivation from public, anon, authenticated;
grant select on public.qadam_motivation to anon, authenticated;
grant update (kk,ru,en) on public.qadam_motivation to authenticated;
create policy motivation_read on public.qadam_motivation
  for select to anon, authenticated using (true);
create policy motivation_edit on public.qadam_motivation
  for update to authenticated using ((select public.qadam_is_editor()))
  with check ((select public.qadam_is_editor()));
insert into public.qadam_motivation (id,kk,ru,en) values
  (1,'Бүгін түсінбегеніңді сұраудан қорықпа. Әр сұрақ сені мақсатыңа жақындатады.',
  'Не бойся спрашивать о том, что пока непонятно. Каждый вопрос приближает тебя к цели.',
  'Ask about anything you don’t understand yet. Each question brings you closer to your goal.');
