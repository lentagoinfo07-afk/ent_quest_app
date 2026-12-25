# Барыс AI серверін қосу

Qadam серверсіз де жұмыс істейді. Онлайн режимге Supabase аккаунтымен кірген оқушы ғана қол жеткізеді. Диалог тарихы, шағын тест пен әлсіз тақырыптарды талдау құрылғыда қалады.

Сервер сұрақты, тілді, пәнді, әрекетті және Qadam базасынан іріктеген төртке дейінгі үзіндіні OpenAI-ға жібереді. Ол аккаунт идентификаторын, диалог тарихын және оқушының таңдаған жауабын модельге жібермейді. Сұрақ ішіне жеке деректер жазбаңыз.

Модель [Structured Outputs](https://developers.openai.com/api/docs/guides/structured-outputs) арқылы үзінді мен қосымша материалды таңдайды немесе жауап беруден бас тартады. Жауап мәтіні мен дереккөзді сервер оқу материалдарынан құрастырады. Базаға үш пәннің курс сұрақтары мен 5-сынып тарих параграфтары кіреді.

## Жергілікті тексеру

Жоба түбірінен Deno 2 арқылы орындаңыз. Бірінші команда оқу материалдарын жаңартқан сайын және әр жариялау алдында қажет. Жасалған `materials.json` файлы Git-ке қосылмайды.

```sh
deno run --allow-read=assets/data --allow-write=supabase/functions/barys-ai/materials.json supabase/prepare_barys.ts
deno check supabase/functions/barys-ai/index.ts supabase/prepare_barys.ts
deno test supabase/tests/barys_test.ts
```

Тесттер Supabase пен OpenAI жауаптарын жергілікті түрде алмастырады. SQL тесті уақытша рөлдер мен `auth` кестесін құрады. Оны тек арнайы бос жергілікті PostgreSQL кластерінде орындаңыз.

```sh
psql -X -v ON_ERROR_STOP=1 -d barys_test -f supabase/tests/barys_limits.psql
```

## Жариялау

1. Supabase CLI арқылы тиісті жобаға кіріңіз. Алдымен `supabase link --project-ref <ref>` және `supabase db push --dry-run` орындаңыз. Жоба мен миграциялар тізімін тексеріп, `supabase db push` арқылы `20261225201326_barys_ai_limits.sql` миграциясын қолданыңыз. Бастапқы қосымша кестелері бөлек `supabase/schema.sql` файлында.
2. Репозиторийден тыс файлға `OPENAI_API_KEY` мәнін жазыңыз. Қалауыңызша `BARYS_MODEL` арқылы Responses API мен Structured Outputs қолдайтын модельді таңдаңыз. Әдепкі модель [gpt-5.4-mini](https://developers.openai.com/api/docs/models/gpt-5.4-mini). Кілтті тек [Supabase Edge Function құпияларына](https://supabase.com/docs/guides/functions/secrets) қосыңыз.

```sh
supabase secrets set --env-file <external-env-file> --project-ref <ref>
supabase functions deploy barys-ai --project-ref <ref>
```

3. Сервер [Supabase Auth](https://supabase.com/docs/guides/functions/auth) арқылы пайдаланушыны тексереді. Flutter жинағына мына параметрлерді қосыңыз. `SUPABASE_ANON_KEY` өрісіне жобаның жария кілті беріледі.

```sh
flutter build apk --release --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<publishable-key> --dart-define=BARYS_AI_ENABLED=true
```

## Шектеулер

Әр аккаунт бір минутта 5, UTC бойынша бір тәулікте 20 сұрау жібере алады. Квота модель шақырылар алдында есептеледі. Лимит асса немесе сервер қолжетімсіз болса, Qadam жергілікті жауапты сақтайды. Сервер `blocked: true` қайтарса, қосымша сол хабарламаны көрсетеді.

Сынама ҰБТ басталғанда `barys_begin_mock()` ағымдағы аккаунтты 45 минутқа бұғаттайды. Аяқталған кезде `barys_end_mock()` бұғаттауды алып тастайды. Сервер модельді шақырар алдында және жауапты жіберерде бұғаттауды тексереді. Емтихан күйін қосымша хабарлайды. Желі үзілсе, басқа құрылғыға бұғаттау жетпеуі мүмкін. Аккаунт иесі өзінің сынағын ерте аяқтай алады.
