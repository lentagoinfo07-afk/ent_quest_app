import { timeline } from './history_practice.mjs';
import { readingSets } from './reading_sets.mjs';
export function expandBank(api) {
  const { t, tr, seq, shuffled, group, unit, problems, facts, cases } = api;
  const combine = (...parts) =>
    tr((_, l) => parts.map((p) => (typeof p === 'string' ? p : p[l])).join(''));
  const list = (a, sep = ' · ') => tr((_, l) => a.map((p) => p[l]).join(sep));
  const join = (a, b) => combine(a, ' — ', b);
  const numbered = (a) =>
    list(
      a.map((x, i) => combine(i + 1 + '. ', x)),
      '\n',
    );
  const ask = (s, ...args) => combine(t(s), '\n', ...args);
  const row = (prompt, choices, explanation) => ({ prompt, choices, explanation });
  const dates = timeline(t);
  const all = dates.flatMap((s) => s.events);
  const year = (x) => tr(() => String(x.year));
  const key = (x) => join(year(x), x.name);
  const explain = (xs) =>
    list(
      xs
        .slice()
        .sort((a, b) => a.year - b.year)
        .map(key),
      '\n',
    );
  const dateModes = [
    'Пробел в летописи|Жылнамадағы бос орын|Missing entry',
    'Даты и личности|Жылдар мен тұлғалар|Dates and people',
    'Между событиями|Оқиғалар арасы|Between events',
    'Проверка дат|Жылдарды тексеру|Checking dates',
    'Два события|Екі оқиға|Two events',
    'Время и эпоха|Уақыт пен дәуір|Time and period',
    'Работа с хронологией|Хронологиямен жұмыс|Reading timelines',
  ];
  for (const [mode, label] of dateModes.entries()) {
    group('history', 'time' + mode, label);
    for (const [g, { heading, events }] of dates.entries()) {
      unit(
        heading,
        events.map((x, i) => {
          const n = g * 5 + i;
          const [a, b, c, d, e] = seq(5).map((k) => events[(i + k) % 5]);
          if (mode === 0 || mode === 1) {
            const ref = all[(n + 11) % 50];
            const delta = Math.abs(ref.year - x.year);
            const before = x.year < ref.year;
            const interval = before
              ? t('Лет до события|Оқиғаға дейінгі жыл саны|Years before the event')
              : t('Лет после события|Оқиғадан кейінгі жыл саны|Years after the event');
            if (!mode)
              return row(
                combine(
                  key(ref),
                  '\n',
                  interval,
                  ': ' + delta + '. ',
                  t('Какое событие пропущено?|Қай оқиға түсіп қалған?|Which event is missing?'),
                ),
                [x, b, c, d].map((p) => p.name),
                explain([x, ref]),
              );
            return row(
              ask(
                'Укажите разницу между годами двух событий.|Екі оқиғаның жыл айырмасын табыңыз.|Find the difference between the calendar years.',
                x.name,
                '\n',
                ref.name,
              ),
              [delta, delta + 1, delta - 1, delta + 10].map((v) => tr(() => String(v))),
              combine(
                explain([x, ref]),
                '\n' + Math.max(ref.year, x.year) + ' − ' + Math.min(ref.year, x.year) + ' = ' + delta,
              ),
            );
          }
          if (mode === 2) {
            const [lo, mid, hi] = [x, all[(n + 13) % 50], all[(n + 27) % 50]].sort(
              (p, q) => p.year - q.year,
            );
            const wrong = shuffled(
              all.filter((v) => v.year < lo.year || v.year > hi.year),
              719 * (n + 1),
            ).slice(0, 3);
            return row(
              ask(
                'Какое событие произошло между этими двумя?|Осы екі оқиғаның арасында не болды?|Which event took place between these two?',
                lo.name,
                '\n',
                hi.name,
              ),
              [mid, ...wrong].map((p) => p.name),
              explain([lo, mid, hi]),
            );
          }
          if (mode === 3)
            return row(
              ask(
                'Найдите верную запись для исторического календаря.|Тарихи күнтізбедегі дұрыс жазбаны табыңыз.|Which calendar entry is accurate?',
                heading,
                ' · ',
                list([a, b, c, d].map(year), ', '),
              ),
              [key(a), join(year(b), c.name), join(year(c), d.name), join(year(d), b.name)],
              explain([a, b, c, d]),
            );
          if (mode === 4) {
            const y = all[(n + 7) % 50],
              z = all[(n + 9) % 50];
            return row(
              ask(
                'В каком порядке следует вписать годы?|Жылдарды қай ретпен жазу керек?|Choose the dates in the order shown.',
                numbered([a.name, y.name]),
              ),
              [
                [a, y],
                [y, a],
                [b, y],
                [a, z],
              ].map((v) => list(v.map(year), ' / ')),
              explain([a, y]),
            );
          }
          if (mode === 5) {
            const century = Math.ceil(a.year / 100);
            return row(
              ask(
                'К какому веку относится событие?|Оқиға қай ғасырға жатады?|Which century does the event belong to?',
                a.name,
              ),
              [0, 1, -1, -2].map((k) => tr(() => String(century + k))),
              combine(key(a), '\n' + ((century - 1) * 100 + 1) + '–' + century * 100 + ' → ' + century),
            );
          }
          const sorted = [a, b, c, d].sort((p, q) => p.year - q.year);
          const pos = (i % 2) + 1;
          const display = shuffled(sorted, 617 * (n + 2));
          return row(
            ask(
              pos === 1
                ? 'Какое событие второе по времени от самого раннего?|Ең ертесінен бастап санағанда екінші оқиға қайсы?|Which is second in chronological order?'
                : 'Какое событие было предпоследним?|Соңғысының алдында қай оқиға болды?|Which event was next to last?',
              numbered(display.map((p) => p.name)),
            ),
            [sorted[pos], ...sorted.filter((p) => p !== sorted[pos])].map((p) =>
              tr(() => String(display.indexOf(p) + 1)),
            ),
            explain(sorted),
          );
        }),
      );
    }
  }

  const triple = (labels, values, seed) => {
    const order = shuffled([0, 1, 2], seed);
    const [a, b, c] = [0, 1, 2].map((i) => order.indexOf(i) + 1);
    return {
      body: combine(
        numbered(labels),
        '\n',
        list(
          order.map((k, j) => combine('ABC'[j] + '. ', values[k])),
          '\n',
        ),
      ),
      answers: [
        [a, b, c],
        [c, a, b],
        [b, a, c],
        [a, c, b],
      ].map((arr) => tr(() => arr.map((k, i) => i + 1 + '–' + 'ABC'[k - 1]).join(', '))),
    };
  };
  const link = t('Установите соответствие.|Сәйкестікті анықтаңыз.|Match the two lists.');
  const factTitles = [
    'Три признака|Үш белгі|Three clues',
    'Неточности в записях|Жазбадағы қателер|Errors in notes',
    'Заголовки и подписи|Атаулар мен жазулар|Headings and labels',
    'Опорные понятия|Тірек ұғымдар|Key concepts',
    'Сравнение понятий|Ұғымдарды салыстыру|Comparing concepts',
  ];
  for (const [mode, title] of factTitles.entries()) {
    group('history', 'concept' + mode, title);
    for (const [g, { label, pairs }] of facts.entries()) {
      unit(
        label,
        seq(5).map((i) => {
          const [a, b, c, d, e] = seq(5).map((k) => pairs[(i + k) % 5]);
          const record = (p) => join(...p);
          const why = (...xs) => list(xs.map(record), '\n');
          const seed = 37121 * (5 * g + i + 1);
          if (mode === 0) {
            const v = triple(
              [a, b, d].map((x) => x[0]),
              [a, b, d].map((x) => x[1]),
              seed,
            );
            return row(combine(link, '\n', v.body), v.answers, why(a, b, d));
          }
          if (mode === 1)
            return row(
              ask(
                'Какой заголовок вместо указанного исправит ошибку?|Қате атаудың орнына қай атауды қойса, жазба дұрыс болады?|Which replacement heading corrects this entry?',
                join(b[0], a[1]),
              ),
              [a, c, d, e].map((x) => x[0]),
              why(a, b),
            );
          if (mode === 2)
            return row(
              ask(
                'Какую подпись надо заменить, чтобы сохранить заголовок?|Атауды сақтап, қай сипаттаманы түзету керек?|Which caption needs correction if headings stay fixed?',
                numbered(shuffled([record(b), record(c), record(e), join(a[0], d[1])], seed)),
              ),
              [d, b, c, e].map((x) => x[1]),
              why(a, d),
            );
          if (mode === 3)
            return row(
              ask(
                'Какое понятие не раскрыто в этих трёх описаниях?|Үш сипаттамада қай ұғым ашылмаған?|Which entry has no definition in this list?',
                numbered([b, c, e].map((p) => p[1])),
              ),
              [a, b, c, e].map((p) => p[0]),
              why(a, b, c, e),
            );
          return row(
            ask(
              'Какие описания подходят к этим двум записям по порядку?|Екі атауға ретімен қандай сипаттамалар сәйкес келеді?|Which descriptions match these entries in order?',
              numbered([a[0], c[0]]),
            ),
            [
              [a, c],
              [b, c],
              [c, a],
              [a, e],
            ].map((z) =>
              list(
                z.map((p) => p[1]),
                ' / ',
              ),
            ),
            why(a, c),
          );
        }),
      );
    }
  }
  const blocks = [
    'Полевая археология|Далалық археология|Field archaeology',
    'Степь и кочевники|Дала мен көшпелілер|Steppe and nomads',
    'Источники и власть|Дерек пен билік|Sources and power',
    'События и решения|Оқиғалар мен шешімдер|Events and decisions',
  ];
  for (const [i, source] of cases.entries()) {
    if (i % 12 === 0) group('history', 'source' + i, blocks[i / 12]);
    const parts = tr((_, l) =>
      source.passage[l]
        .split('\n')
        .filter((s) => s.includes(' — '))
        .map((s) => s.split(/ — (.*)/)),
    );
    const labels = seq(4).map((k) => tr((_, l) => parts[l][k][0]));
    const descriptions = seq(4).map((k) => tr((_, l) => parts[l][k][1]));
    const pair = (k) => join(labels[k], descriptions[k]);
    const ordered = seq(4);
    // Only locally assigned codes and simulated observations require the complete record.
    const needsRecord = [9, 12, 13, 15, 16, 17, 19, 24, 27, 30, 31, 38].includes(i);
    const body = needsRecord
      ? combine(source.title, '\n', source.passage, '\n')
      : combine(source.title, '\n');
    unit(
      source.title,
      seq(12).map((j) => {
        const n = j % 4;
        const [a, b, c, d] = ordered.map((k) => (n + k) % 4);
        const why = (...xs) => list(xs.map(pair), '\n');
        if (j < 4)
          return row(
            combine(
              body,
              t(
                'К какой позиции относится описание?|Сипаттама қай атауға сәйкес келеді?|Which entry fits the description?',
              ),
              '\n',
              descriptions[a],
            ),
            [a, b, c, d].map((k) => labels[k]),
            pair(a),
          );
        if (j < 8) {
          const v = triple(
            [a, c, b].map((k) => labels[k]),
            [a, c, b].map((k) => descriptions[k]),
            (i * 4 + n + 1) * 78912,
          );
          return row(combine(body, link, '\n', v.body), v.answers, why(a, b, c));
        }
        const entries = [join(labels[a], descriptions[c]), pair(b), pair(d), pair(c)];
        const candidates = shuffled(entries, 3731 * (i * 4 + n + 1));
        return row(
          combine(
            body,
            t(
              'В какой строке нарушено соответствие?|Қай жолдағы сәйкестік қате?|Which entry is mismatched?',
            ),
            '\n',
            numbered(candidates),
          ),
          entries.map((v) => tr(() => String(candidates.indexOf(v) + 1))),
          why(a, c),
        );
      }),
    );
  }
  const sets = seq(4).map((k) => problems(k + 16, false));
  group('math', 6, 'Расчёты и моделирование|Есептеу және модельдеу|Calculation and modelling');
  for (let n = 0; n < 4; n++)
    for (let d = 0; d < 4; d++)
      for (let j = 0; j < 2; j++) {
        const ix = (j ? [2, 3, 4, 7, 9] : [0, 1, 5, 6, 8]).map((k) => d * 10 + k);
        const title = t(
          [
            'Проценты и доли|Пайыздар мен үлестер|Percentages and shares',
            'Анализ данных|Деректерді талдау|Data analysis',
            'Зависимости|Тәуелділіктер|Relationships',
            'Измерения|Өлшемдер|Measurements',
          ][d],
        );
        unit(
          combine(title, ' · ' + (n * 2 + j + 1)),
          ix.map((k) => sets[n][k]),
          {
            levels: j ? 'AAABC' : 'AABBC',
            domains: String(d + 1).repeat(5),
            skills: ix.map((k) => 'math-' + k),
          },
        );
      }
  readingSets(api);
}
