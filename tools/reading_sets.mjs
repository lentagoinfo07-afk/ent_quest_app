import assert from 'node:assert/strict';

// Each set contributes three passages. The mock sampler can combine them independently.
export function readingSets({ t, tr, seq, group, unit, projects, cases, shuffled }) {
  const names =
    'Айша|Айша|Aisha;Тимур|Тимур|Timur;Зере|Зере|Zere;Дана|Дана|Dana;Олжас|Олжас|Olzhas;Али|Әли|Ali;Мира|Мира|Mira;Аслан|Аслан|Aslan;Лаура|Лаура|Laura;Дамир|Дамир|Damir;Амина|Әмина|Amina'
      .split(';')
      .map(t);
  const places =
    'читальный зал|оқу залы|reading room;мастерская|шеберхана|workshop;внутренний двор|ішкі аула|courtyard;балкон|балкон|balcony;фойе|кіреберіс зал|lobby;малый зал|кіші зал|small hall;галерея|галерея|gallery;студия|студия|studio;медиатека|медиатека|media library'
      .split(';')
      .map(t);
  const kinds = ['Анонс|Хабарландыру|Notice', 'Дневник|Күнделік|Diary', 'Письмо|Хат|Letter'];
  const headers = [
    'Как читать объявление|Хабарландыруды оқу|Reading a notice',
    'Детали и контекст|Дерек пен мәнмәтін|Details and context',
    'Точка зрения автора|Автор көзқарасы|Author viewpoint',
    'Рассказ и документ|Әңгіме мен құжат|Narrative and record',
    'Замысел редактора|Редактордың ойы|Editorial intent',
    'Проверка выводов|Қорытындыны тексеру|Testing conclusions',
    'Сопоставление текстов|Мәтіндерді салыстыру|Comparing texts',
  ];
  const cat = (...xs) => tr((_, l) => xs.map((x) => (typeof x === 'string' ? x : x[l])).join(''));
  const pool = (list, n) => [
    list[n % list.length],
    ...shuffled(
      list.filter((_, i) => i !== n % list.length),
      31991 * (n + 1),
    ).slice(0, 3),
  ];
  const strings = (...args) => args.map(t);
  const allBodies = new Set();
  for (let n = 0; n < 70; n++) {
    if (n % 10 === 0) group('reading', 6 + n / 10, headers[n / 10]);
    const records = [];
    const p = projects[n % 22],
      b = projects[(n + 1 + Math.floor(n / 22) * 4) % 22];
    const person = pool(names, n + Math.floor(n / 22)),
      loc = pool(places, n * 2 + Math.floor(n / 9));
    const hour = 9 + (n % 7);
    const times = [hour, hour + 1, hour + 2, hour + 3].map((h) =>
      tr(() => String(h).padStart(2, '0') + ':00'),
    );
    const slots = { p, b, a: person, l: loc, h: times };
    const fmt = (s) => tr((_, l) => t(s)[l].replace(/@([pbalhtd])(\d)/g, (_, k, i) => slots[k][i][l]));
    function passage(title, body, min, max) {
      for (const [l, v] of Object.entries(body)) {
        const words = v.trim().split(/\s+/).length;
        assert(words >= min && words <= max, [n, l, words, min, max].join(' '));
        assert(!allBodies.has(v));
        allBodies.add(v);
      }
      return (prompt, choices, explanation) => {
        const q = typeof prompt === 'string' ? fmt(prompt) : prompt;
        records.push({
          prompt: cat('«', title, '». ', q),
          choices,
          explanation: typeof explanation === 'string' ? fmt(explanation) : explanation,
          context: { title, body },
        });
      };
    }
    const kind = Math.floor(n / 22) % 3;
    const shortTitle = cat(t(kinds[kind]), ' · ', p[0], ' · ', loc[3]);
    const brief = fmt(
      [
        'В субботу пройдёт открытая встреча «@p0». В старой программе остались две строки: «@l1» и «@h1». Пожалуйста, зачеркните их. Теперь место встречи — @l0. Двери откроются в @h0, а обсуждение начнётся в @h2. Сначала выступит @a1. Затем @a0 покажет, как изменился проект. @a2 запишет вопросы из зала. Тем, кто не успеет прийти к началу, организаторы советуют посмотреть запись. Ссылку разместят вечером на странице проекта.|Сенбі күні «@p0» жобасының ашық кездесуі өтеді. Ескі бағдарламада «@l1» және «@h1» деген екі жол қалған. Оларды сызып тастаңыз. Жаңа кездесу орны — @l0. Есіктің ашылу уақыты — @h0, ал талқылаудың басталуы — @h2. Алдымен @a1 сөз сөйлейді. Содан кейін @a0 жобаның қалай өзгергенін көрсетеді. @a2 залдан түскен сұрақтарды жазып алады. Басына үлгермегендерге ұйымдастырушылар бейнежазбаны көруге кеңес береді. Сілтеме кешке жобаның ресми парақшасында жарияланады.|The public meeting for “@p0” takes place on Saturday. The old programme still says “@l1” and “@h1”. Please cross out both lines. The new meeting place is the @l0. Doors open at @h0 and discussion starts at @h2. First @a1 will speak. Then @a0 will show how the project changed. @a2 will collect questions from the audience. Latecomers can watch a recording. The link will appear on the project page this evening.',
        'Сегодня я впервые отвечаю за звук на встрече «@p0». В @h0 мы с командой проверили микрофоны. Из первого ряда поступило сообщение о неполадке. Его автор — @a2. На замену кабеля ушёл час. Зрителей впустили в @h1. Я думал, что первым на сцену выйдет @a0, но ведущий передал слово другому участнику. Это был наш фотограф. В журнале выступлений теперь такой порядок: @a1, @a0, @a3. Завтра я подпишу записи по журналу.|Бүгін «@p0» кездесуінде дыбысқа алғаш рет мен жауап бердім. Сағат @h0 болғанда топпен бірге микрофондарды тексердік. Алдыңғы қатардағы ақауды @a2 байқады. Сымды ауыстыруға бір сағат кетті. Сағат @h1 болғанда көрермендерді кіргіздік. Сахнаға бірінші болып @a0 шығады деп ойладым. Бірақ жүргізуші сөзді басқа қатысушыға берді. Ол біздің фотограф еді. Журналдағы рет енді мынадай: @a1, @a0, @a3. Ертең әр дыбыс жазбасына осы журнал бойынша атау беремін.|Today I managed sound for “@p0” for the first time. At @h0 our team tested the microphones. @a2 noticed a fault in the front row. It took an hour to replace the cable. We let the audience in at @h1. I expected @a0 to take the stage first but the host invited our photographer instead. The running order in the log now reads @a1, @a0, @a3. Tomorrow I will use the log to label the recordings.',
        'Редакция, спасибо за заметку о проекте «@p0». В подписи к снимку перепутаны роли. Автор фотографии — @a0. На переднем плане стоит @a1, дальше видна доска с расписанием. Слова под снимком принадлежат нашему гостю по имени @a2. Просим сохранить цитату, но исправить подпись до выхода бумажного номера. В электронном выпуске уже внесли исправление. Снимок тоже оставьте: другого общего кадра у нас нет.|Құрметті редакция, «@p0» жобасы туралы мақалаға рақмет. Суреттің астында адамдардың атқарған қызметі шатасып кеткен. Сурет авторы — @a0. Алдыңғы қатарда @a1 тұр, оның артында кесте ілінген тақта көрінеді. Сурет астындағы сөзді @a2 есімді қонағымыз айтқан. Дәйексөзді сақтап, қағаз нұсқасы шыққанға дейін суреттің түсіндірмесін түзетуді сұраймыз. Электронды нұсқаға түзету енгізілді. Суретті де қалдырыңыздар, өйткені қолымызда топ түгел түскен басқа бірде-бір сурет жоқ.|Dear editors, thank you for covering “@p0”. The caption mixes up several roles. The photographer is @a0. The person in the foreground is @a1, with a timetable on the board behind them. The words below the photograph are those of our guest @a2. Please keep the quote but correct the caption before the print edition goes out. The online edition is already correct. Keep the picture too, as we have no other group photograph.',
      ][kind],
    );
    const short = passage(shortTitle, brief, 60, 100);
    const first = (k) => [person[k], ...person.filter((_, j) => j !== k)];

    if (kind === 0) {
      short(
        'Кто покажет изменения?|Өзгерістерді кім көрсетеді?|Who will present the changes?',
        first(0),
        'После вступления изменения покажет @a0.|Кіріспеден кейін өзгерістерді @a0 көрсетеді.|@a0 presents the changes after the opening.',
      );
      if (n % 2)
        short(
          'Где состоится встреча?|Кездесу қайда өтеді?|Where will the meeting take place?',
          loc,
          'В исправленной программе указано новое место — @l0.|Түзетілген бағдарламадағы орын — @l0.|The revised venue is the @l0.',
        );
      else
        short(
          'Когда начнётся обсуждение?|Талқылау қашан басталады?|When does the discussion start?',
          [times[2], times[0], times[1], times[3]],
          'Двери откроются раньше, обсуждение начнётся в @h2.|Есік ерте ашылады. Талқылау уақыты — @h2.|Doors open earlier. Discussion begins at @h2.',
        );
    } else if (kind === 1) {
      short(
        'Кто первым выступил перед зрителями?|Көрермен алдында бірінші кім сөйледі?|Who spoke first?',
        first(1),
        'В журнале первым стоит имя @a1.|Журналдағы бірінші есім — @a1.|The log lists @a1 first.',
      );
      short(
        'От кого поступило сообщение о неполадке?|Ақауды кім байқады?|Who noticed the fault?',
        first(2),
        'О проблеме сообщил участник по имени @a2.|Ақауды байқаған адам — @a2.|The account attributes the discovery to @a2.',
      );
    } else {
      short(
        'Чьи слова приведены под снимком?|Сурет астында кімнің сөзі берілген?|Whose words appear below the picture?',
        first(2),
        'В письме назван гость — @a2.|Хатта қонақтың есімі аталған — @a2.|The letter credits guest @a2.',
      );
      short(
        'Кого указать как фотографа?|Фотограф ретінде кімді көрсету керек?|Who should receive photo credit?',
        first(0),
        'Автор кадра — @a0.|Сурет авторы — @a0.|The picture was taken by @a0.',
      );
    }
    // Compare an original record with an editor's choices.
    const source =
      n < 48
        ? cases[n]
        : {
            title: p[0],
            passage: fmt(
              'Проблема — @p1\nПервое решение — @p2\nВторое решение — @p3\nИзменение условий — @p5|Мәселе — @p1\nАлғашқы шешім — @p2\nЕкінші шешім — @p3\nЖағдайдың өзгеруі — @p5|Problem — @p1\nFirst solution — @p2\nSecond solution — @p3\nChange in conditions — @p5',
            ),
          };
    const lines = tr((_, l) =>
      source.passage[l]
        .split('\n')
        .filter((x) => x.includes(' — '))
        .map((x) => x.split(/ — (.*)/)),
    );
    const ids = shuffled(seq(4), 89171 * (n + 1));
    const fields = (k) => ids.map((j) => tr((_, l) => lines[l][j][k]));
    const tags = fields(0),
      details = fields(1);
    slots.t = tags;
    slots.d = details;
    const title = source.title;
    const notes = fmt(
      [
        'В редакцию пришли четыре записи. Порядок строк меняли при вёрстке, поэтому он не указывает на время событий. В первой версии макета строка «@t0» стояла на обложке, но после обсуждения её перенесли внутрь. Теперь на обложке стоит «@t1».\n|Редакцияға төрт жазба келді. Бетті әзірлегенде жолдардың реті өзгерді, сондықтан олар оқиғаның уақытын білдірмейді. Алғашқы нұсқада мұқабаға «@t0» деген жол шыққан еді. Талқылаудан кейін ол ішкі бетке ауысты. Қазір мұқабада «@t1» деп жазылған.\n|Four entries reached the editors. The order was changed during layout and does not indicate chronology. In the first draft the cover featured “@t0”, but after discussion it moved inside. The cover now reads “@t1”.\n',
        'В школьной студии готовят аудиогид. Ведущий записал четыре фрагмента. Две дорожки случайно получили одинаковый номер. Звукорежиссёр восстановил подписи по рукописи. По просьбе слушателей выпуск откроет запись «@t1». Раньше первой шла запись «@t0».\n|Мектеп студиясында аудиогид әзірленіп жатыр. Жүргізуші төрт үзінді жазып алды. Екі үзіндіге байқаусызда бірдей нөмір берілген. Дыбыс режиссері қолжазбаға қарап атауларын қалпына келтірді. Тыңдаушылардың өтінішімен хабарды «@t1» жазбасы ашады. Бұрын алдымен «@t0» берілетін.\n|A school studio is making an audio guide. The presenter recorded four clips. Two files accidentally received the same number. The sound engineer restored their labels from the script. At listeners’ request “@t1” will open the programme. Originally “@t0” came first.\n',
      ][n % 2],
    );
    const end = fmt(
      'Редактор сохранил исходные формулировки. Отдельный цвет получили слова, которые читатели просили пояснить. Цвет не означает, что запись важнее остальных. Полный список доступен в приложении. Прежде чем делать вывод, автор советует прочитать все четыре записи вместе.|Редактор бастапқы сөздерді сақтады. Оқырман түсіндіруді сұраған сөздер басқа түспен берілді. Түс сол жазбаның өзгелерден маңызды екенін білдірмейді. Толық тізімді қосымшадан табуға болады. Автор қорытынды жасамас бұрын төрт жазбаны бірге оқып, олардың мазмұнын өзара салыстыруға кеңес береді.|The editor retained the original wording. Colour marks words that readers wanted explained. It does not rank entries by importance. The full list is in the appendix. Before drawing a conclusion the author recommends reading all four entries together.',
    );
    const transcript = cat(
      notes,
      tr((_, l) => lines[l].map((v) => v.slice(0, 2).join(' — ')).join('\n')),
      '\n',
      end,
    );
    const extra = t(
      ' В следующем выпуске редактор обещал ответить на вопросы о значении выделенных слов и привести примеры.| Редактор келесі шығарылымда белгіленген сөздердің мағынасын түсіндіріп, әрқайсысына жеке мысал келтіруге уәде берді.| The editor promised to explain the marked terms with examples in the next issue.',
    );
    const medium = passage(
      title,
      tr((_, l) => transcript[l] + (transcript[l].split(/\s+/).length < 100 ? extra[l] : '')),
      100,
      150,
    );
    medium(
      n % 2
        ? 'Какой фрагмент теперь звучит первым?|Енді қай үзінді бірінші естіледі?|Which clip now plays first?'
        : 'Что теперь вынесено на обложку?|Мұқабада қазір қай жазба бар?|What is now on the cover?',
      [tags[1], tags[0], tags[2], tags[3]],
      'Первоначальный выбор «@t0» заменили на «@t1».|Алғашқы «@t0» жазбасын «@t1» алмастырды.|The initial choice “@t0” was replaced by “@t1”.',
    );
    medium(
      'Какой фрагмент относится к записи «@t2»?|«@t2» жазбасына қай үзінді сәйкес келеді?|Which detail belongs to “@t2”?',
      [details[2], details[0], details[1], details[3]],
      '@t2 — @d2|@t2 — @d2|@t2 — @d2',
    );
    if (n % 3 === 0)
      medium(
        'Для чего в тексте использован цвет?|Мәтінде түс не үшін қолданылған?|What does colour indicate in this edition?',
        strings(
          'Читатели попросили разъяснить слова|Оқырмандар сөздерді түсіндіруді сұрады|Readers asked for clarification',
          'Хронологию событий|Оқиғалар ретін|Chronology',
          'Важность записи|Жазба маңызын|Importance',
          'Сомнение в точности|Дәлдігіне күмәнді|Doubt about accuracy',
        ),
        'Редактор выделил слова по просьбе аудитории.|Редактор оқырман өтініші бойынша сөздерді белгіледі.|Readers wanted the marked words explained.',
      );
    else if (n % 3 === 1)
      medium(
        'Где можно найти все записи вместе?|Барлық жазбаны бірге қайдан табуға болады?|Where can all the entries be found together?',
        strings(
          'В приложении|Қосымшада|In the appendix',
          'В заголовке|Тақырыпта|In the heading',
          'В сноске|Сілтемеде|In a footnote',
          'В указателе имён|Есімдер көрсеткішінде|In the name index',
        ),
        'В конце текста дано место полного списка.|Толық тізімнің орны мәтін соңында көрсетілген.|The final paragraph identifies the appendix.',
      );
    else
      medium(
        'Как обозначена запись со словами «@d3»?|«@d3» деген сөздер қай жазбада берілген?|Which label accompanies “@d3”?',
        [tags[3], tags[0], tags[1], tags[2]],
        '@t3 — @d3|@t3 — @d3|@t3 — @d3',
      );

    const longTitle = cat(p[0], ' / ', b[0]);
    const lead = fmt(
      [
        'Первая страница журнала была уже готова, когда в редакции зазвонил телефон. «Вы уверены, что мы это доказали?» — спросил голос в трубке. На странице стоял крупный заголовок об успехе двух команд. Под ним были только две фотографии. До печати оставался день. Мы отложили макет и раскрыли рабочие тетради.|Журналдың алғашқы беті дайын болғанда редакцияда телефон шырылдады. «Мұны дәлелдегенімізге сенімдісіз бе?» деген дауыс естілді. Бетте екі топтың табысы туралы ірі тақырып тұрды. Астында екі сурет қана бар еді. Баспаханаға жіберуге бір күн қалды. Біз әзір бетті шетке қойып, жұмыс дәптерлерін аштық.|The first page was ready when the phone rang in the editorial office. “Are you sure we proved that?” asked a voice. A large headline announced the success of two teams. Beneath it were just two photographs. We had a day before printing. We put the layout aside and opened the field notebooks.',
        'На выставке школьных проектов мне дали две наклейки. Зелёную просили приклеить рядом с самым убедительным доказательством, синюю — рядом с вопросом, который стоит изучить дальше. Я сразу потянулся к самой яркой диаграмме. Но соседка по очереди попросила прочитать мелкую подпись под ней. Я убрал наклейки в карман и пошёл искать авторов.|Мектеп жобаларының көрмесінде маған екі жапсырма берді. Жасылын ең нанымды дәлелдің қасына, көгін әрі қарай зерттеуге тұрарлық сұрақтың қасына жапсыру керек еді. Мен ең жарқын диаграммаға қол создым. Бірақ кезектегі көршім оның астындағы ұсақ жазуды оқуды өтінді. Жапсырмаларды қалтама салып, авторларды іздеп кеттім.|At the school exhibition I received two stickers. Green was for the strongest evidence and blue for a question worth exploring further. I reached for the brightest chart. Then someone in the queue asked me to read the small print underneath. I put the stickers in my pocket and went looking for the authors.',
        'В начале занятия учитель вывел на экран одну фразу: «Всё получилось». Мы должны были решить, можно ли оставить её в отчёте. Половина класса сразу подняла руки. Другие попросили назвать цель работы. Вместо ответа учитель раздал две папки и предложил обменяться ими через десять минут. Вот что я выписал из каждой.|Сабақ басында мұғалім экранға «Бәрі сәтті болды» деген жалғыз сөйлем шығарды. Оны есепте қалдыруға бола ма деген сұраққа жауап беруіміз керек еді. Сыныптың жартысы бірден қол көтерді. Басқалары жұмыстың мақсатын сұрады. Мұғалім жауап орнына екі бума таратып, он минуттан кейін оларды алмастыруды ұсынды. Әр бумадан мына мәліметтерді жазып алдым.|At the start of class the teacher displayed just one sentence. “Everything worked.” We had to decide whether it belonged in a report. Half the class immediately raised their hands. Others asked about the aim of the work. Instead of answering, our teacher handed out two folders and asked us to exchange them after ten minutes. Here are my notes.',
      ][n % 3],
    );
    const x = 12 + (n % 9),
      y = 3 + (n % 6),
      z = 4 + (n % 7);
    const core = fmt(
      '«@p0». @p1 В графе «Было» значится «@p2», а в графе «Стало» — «@p3». Команда вела учёт по показателю «@p4». Число случаев за первую неделю — X, за вторую — Y. На полях есть ещё одна пометка. @p5\n\n«@b0». @b1 Здесь предложили сразу два решения. Первое — @b2. Второе — @b3. Оба пока обсуждаются. Число отзывов о первом предложении в папке — Z. Второе появилось вчера, поэтому его ещё не видели участники опроса.|«@p0». @p1 «Бұрын» деген бағанда «@p2», ал «Қазір» деген бағанда «@p3» деп жазылған. Топ «@p4» деген көрсеткішті есепке алған. Алғашқы аптада X жағдай, келесі аптада Y жағдай тіркелді. Беттің шетінде тағы бір ескертпе бар. @p5\n\n«@b0». @b1 Мұнда бірден екі шешім ұсынылған. Біріншісі — @b2. Екіншісі — @b3. Екеуі де әзірге талқыланып жатыр. Бумада бірінші ұсыныс туралы Z пікір бар. Екінші ұсыныс кеше ғана түскендіктен, сауалнамаға қатысқандар оны әлі көрмеген.|“@p0”. @p1 The original approach was “@p2”. Its replacement was “@p3”. The team tracked the indicator “@p4”. They counted X cases in the first week and Y in the next. One further note appears in the margin. @p5\n\n“@b0”. @b1 Two solutions were proposed. The first was @b2. The second was @b3. Both are still under discussion. The file contains Z comments on the first proposal. The second arrived just yesterday so the people surveyed have not yet seen it.',
    );
    const close = fmt(
      'Теперь мне кажется, что короткая похвала скрывает самое интересное. В первом случае есть наблюдение, но несколько возможных объяснений. Во втором даже самый восторженный отзыв пока говорит лишь об ожиданиях. Я предложил поместить рядом с каждым итогом пустую строку для следующего вопроса. В первую строку я вписал просьбу повторить сравнение при одинаковых условиях. Во вторую — просьбу показать обе идеи одним и тем же людям, а затем испытать их на практике. Обе строки оставили открытыми для ответов.|Енді маған қысқа мақтау сөз ең қызықты тұсты жасырып тұрғандай көрінеді. Бірінші топта бақылау бар, бірақ оны бірнеше жолмен түсіндіруге болады. Екінші топтағы ең жылы пікірдің өзі әзірге тек үмітті білдіреді. Мен әр қорытындының қасына келесі сұраққа арналған бос жол қалдыруды ұсындым. Бірінші жолға бірдей жағдайда салыстыруды қайталау туралы өтініш жаздым. Екіншісіне екі ойды да бір топ адамға көрсетіп, содан кейін іс жүзінде сынап көруді сұрап жаздым. Екі жолды да жауап жазу үшін ашық қалдырдық.|Now I feel that a short compliment hides the most interesting part. In the first case we have an observation with several possible explanations. In the second even a glowing review tells us only about expectations. I suggested leaving a blank line beside each result for a further question. On the first line I asked for another comparison under equal conditions. On the second I asked that the same people see both ideas before a practical trial. Both lines were left open for replies.',
    );
    const body = tr((_, l) =>
      [lead[l], core[l].replace(/\b[XYZ]\b/g, (k) => ({ X: x, Y: y, Z: z })[k]), close[l]].join('\n\n'),
    );
    const long = passage(longTitle, body, 150, 350);
    const opts = [p[2], p[3], b[2], b[3]];
    const methods = [
      'Какой подход первым использовали в проекте «@p0»?|«@p0» жобасында бастапқыда қай тәсіл қолданылды?|Which approach was originally used in “@p0”?',
      'Что пришло на смену прежнему способу в первой группе?|Бірінші топта бұрынғы тәсілді не алмастырды?|What replaced the original method in the first group?',
      'Какое предложение уже получило отзывы?|Қай ұсынысқа пікір берілді?|Which proposal has received feedback?',
      'О чём участники опроса ещё не знали?|Сауалнамаға қатысқандар нені әлі білмеді?|Which proposal was unknown to respondents?',
    ];
    const k = n % 4;
    long(
      methods[k],
      [opts[k], ...opts.filter((_, j) => j !== k)],
      k < 2
        ? 'Раньше — @p2. Теперь — @p3.|Бұрын — @p2. Қазір — @p3.|Before — @p2. Now — @p3.'
        : 'Отзывы касались первого предложения «@b2». Позднее добавили «@b3».|Пікірлер алғашқы «@b2» ұсынысына қатысты. Кейін «@b3» қосылды.|Comments concerned “@b2”. Later the team added “@b3”.',
    );
    const nums = [x, y, z, x + y];
    const j = n % 3;
    long(
      [
        'Сколько случаев зарегистрировали сначала?|Алғашқы аптада қанша жағдай тіркелді?|How many cases were recorded initially?',
        'Сколько случаев зафиксировали во вторую неделю?|Екінші аптада қанша жағдай тіркелді?|How many cases were recorded in week two?',
        'Сколько отзывов лежало в папке?|Бумада қанша пікір болды?|How many comments were in the file?',
      ][j],
      [...new Set([nums[j], ...nums, x + 2, x + 3])].slice(0, 4).map((v) => tr(() => String(v))),
      cat(
        t(
          'Первая неделя / вторая неделя / отзывы|Бірінші апта / екінші апта / пікірлер|First week / second week / comments',
        ),
        ' — ' + nums.slice(0, 3).join(' / '),
      ),
    );

    const near = (ix) => [p, b, projects[(n + 2) % 22], projects[(n + 3) % 22]].map((v) => v[ix]);
    if (n % 2 === 0)
      long(
        'Что ещё могло повлиять на результат первой команды?|Бірінші топтың нәтижесіне тағы не әсер етуі мүмкін?|What else might have affected the first result?',
        near(6),
        'Пометка на полях даёт подсказку. @p5|Бет шетіндегі ескертпеге назар аударыңыз. @p5|Consider the marginal note. @p5',
      );
    else
      long(
        'Что считали каждую неделю?|Апта сайын нені есептеген?|What did the team count each week?',
        near(4),
        'В первом отчёте указан показатель «@p4».|Алғашқы есепте «@p4» көрсеткіші берілген.|The first report specifies “@p4”.',
      );
    if (n % 2)
      long(
        'Зачем автор оставляет место рядом с итогами?|Автор қорытындының қасына неге бос орын қалдырады?|Why leave space beside the results?',
        strings(
          'Для продолжения проверки|Тексеруді жалғастыру үшін|To continue the investigation',
          'Для подписи фотографа|Фотографтың қолы үшін|For a photographer’s signature',
          'Для рейтинга команд|Топтар рейтингі үшін|To rank the teams',
          'Для списка участников|Қатысушылар тізімі үшін|To list participants',
        ),
        'Обе строки содержат предложения по проверке.|Екі жолда да тексеру ұсыныстары бар.|Both lines suggest further tests.',
      );
    else
      long(
        'Почему нельзя сравнить отзывы о двух предложениях?|Екі ұсыныс туралы пікірлерді неге салыстыруға болмайды?|Why cannot the feedback on both proposals be compared?',
        strings(
          'Вторую идею не показывали опрошенным|Екінші ойды қатысушыларға көрсетпеген|Respondents never saw the second idea',
          'Часть ответов утеряна|Жауаптардың бір бөлігі жоғалған|Some answers were lost',
          'Опрос был анонимным|Сауалнама жасырын өтті|It was anonymous',
          'Оба решения уже внедрили|Екі шешім де енгізілген|Both were implemented',
        ),
        'Вторая идея возникла после опроса.|Екінші ұсыныс сауалнамадан кейін түскен.|The second proposal came after the survey.',
      );
    const analysis = [
      [
        'Что побудило вернуться к записям?|Жазбаларды қайта қарауға не түрткі болды?|What prompted a review of the notes?',
        'Сомнение собеседника|Қоңырау шалған адамның күмәні|A caller’s doubt',
        'Звонок заставил проверить заголовок.|Қоңырау тақырыпты тексеруге түрткі болды.|The call prompted a check of the headline.',
      ],
      [
        'Для чего предназначалась синяя наклейка?|Көк жапсырма неге арналған?|What was the blue sticker for?',
        'Для перспективного вопроса|Зерттеуге тұрарлық сұраққа|A question worth investigating',
        'Цвета различали доказательство и будущий вопрос.|Түстер дәлел мен келесі сұрақты ажыратты.|The colours distinguish evidence from further inquiry.',
      ],
      [
        'Зачем учитель предложил обменяться папками?|Мұғалім бумаларды алмастыруды не үшін ұсынды?|Why did the teacher suggest exchanging folders?',
        'Чтобы проверить общую оценку по двум отчётам|Жалпы бағаны екі есеппен тексеру үшін|To test the claim against both reports',
        'Нужно было оценить фразу об успехе.|Табыс туралы сөйлемді бағалау қажет болды.|The class had to evaluate a claim of success.',
      ],
    ][n % 3];
    long(
      analysis[0],
      strings(
        analysis[1],
        ...(n % 3 === 0
          ? [
              'Потеря фотографий|Суреттердің жоғалуы|Missing photographs',
              'Перенос срока печати|Басу мерзімінің өзгеруі|A change of printing date',
              'Ошибка в имени|Есімдегі қате|A misspelled name',
            ]
          : [
              'Для выбора победителя|Жеңімпазды таңдау үшін|To select a winner',
              'Для исправления даты|Күнді түзету үшін|To correct a date',
              'Для подсчёта гостей|Қонақтарды санау үшін|To count visitors',
            ]),
      ),
      analysis[2],
    );
    unit(cat(shortTitle, ' / ', title), records.slice(0, 5), {
      levels: 'AAAAB',
      passages: [2, 3],
      skills: ['story-' + (n % 22), 'record-' + n],
    });
    unit(longTitle, records.slice(5), {
      levels: 'ABBCC',
      passages: [5],
      skills: ['story-' + (n % 22), 'story-' + projects.indexOf(b)],
    });
  }
}
