import 'dart:math' as math;

enum HelpKind { hint, concept, example, steps, review }

/// Retrieval-only tutor. User input selects an intent, never an answer source.
class TutorTask {
  const TutorTask({
    required this.subject,
    required this.id,
    required this.prompt,
    required this.lang,
    this.correct,
    this.picked,
    this.explanation,
  });
  final String subject, id, prompt, lang;
  final String? correct, picked, explanation;
  bool get reviewed => correct != null;
  bool get allowed => const {'math', 'history', 'reading'}.contains(subject);
  String tr(String kk, String ru, String en) => lang == 'kk'
      ? kk
      : lang == 'en'
      ? en
      : ru;
  String label(HelpKind kind) => switch (kind) {
    HelpKind.hint => tr('Ишара', 'Подсказка', 'Hint'),
    HelpKind.concept => tr('Түсіндір', 'Объясни', 'Explain'),
    HelpKind.steps => tr('Неден бастаймын?', 'С чего начать?', 'First step'),
    HelpKind.example => tr('Ұқсас мысал', 'Пример', 'Example'),
    HelpKind.review => tr('Талдау', 'Разбор', 'Review'),
  };
  String get limit => tr(
    'Осы тапсырма бойынша ғана көмектесемін. Төменнен көмек түрін таңда.',
    'Я помогаю только с этим заданием. Выбери вид помощи ниже.',
    'I can only help with this task. Choose a help option below.',
  );
  String get locked => tr(
    'Алдымен өз жауабыңды тексер. Содан кейін бірге талдаймыз.',
    'Сначала проверь свой ответ. Затем разберём решение.',
    'Check your answer first, then we can review it.',
  );
  String reply(HelpKind? kind) {
    if (!allowed || kind == null) return limit;
    if (kind == HelpKind.review) {
      if (!reviewed) return locked;
      return [
        if (picked != null && picked != correct)
          tr(
            'Сенің жауабың: $picked',
            'Твой ответ: $picked',
            'Your answer: $picked',
          ),
        tr(
          'Дұрыс жауап: $correct',
          'Верный ответ: $correct',
          'Correct answer: $correct',
        ),
        ?explanation,
      ].join('\n\n');
    }
    if (subject == 'math') {
      final rule = mathGuides[id];
      if (rule == null) return limit;
      final row =
          rule[lang == 'kk'
                  ? 0
                  : lang == 'en'
                  ? 2
                  : 1]
              .split('|');
      return switch (kind) {
        HelpKind.hint => row[0],
        HelpKind.steps => row[1],
        HelpKind.example => row[2],
        _ => '${row[0]} ${row[1]}',
      };
    }
    if (subject == 'reading') {
      final main = id == 'read-1' || id == 'read-6';
      final inference = id == 'read-3' || id == 'read-8';
      return switch (kind) {
        HelpKind.hint =>
          main
              ? tr(
                  'Қай ой барлық абзацты біріктіреді?',
                  'Какая мысль объединяет все абзацы?',
                  'Which idea connects every paragraph?',
                )
              : inference
              ? tr(
                  'Екі деректі байланыстыр. Мәтінде жоқ болжамды алып таста.',
                  'Свяжи два факта. Исключи предположения без опоры на текст.',
                  'Connect two facts. Exclude unsupported assumptions.',
                )
              : tr(
                  'Сұрақтағы негізгі сөздің мәтіндегі синонимін ізде.',
                  'Найди в тексте синоним ключевого слова из вопроса.',
                  'Find a synonym of the key word in the passage.',
                ),
        HelpKind.example => tr(
          '«Жаңбыр жауды. Ойын тоқтады». Ойынның тоқтауы — дерек. Алаңды су басты деу — болжам.',
          '«Пошёл дождь. Матч остановили». Остановка матча — факт. Затопление поля — догадка.',
          '“It rained. The match stopped.” The stop is a fact. A flooded pitch is a guess.',
        ),
        HelpKind.steps => tr(
          'Сұрақты бір сөйлеммен қайтала. Мәтіннен оны дәлелдейтін жолды тап.',
          'Перефразируй вопрос. Найди строку, которая подтверждает ответ.',
          'Rephrase the question. Find a supporting sentence.',
        ),
        _ => tr(
          'Негізгі ой бүкіл мәтінді қамтиды. Дерек нақты айтылады, ал қорытынды бірнеше деректен шығады.',
          'Главная мысль охватывает весь текст. Факт указан прямо, вывод связывает несколько фактов.',
          'A main idea covers the whole passage. Facts are explicit. An inference connects facts.',
        ),
      };
    }
    if (kind == HelpKind.hint && historyHints.containsKey(id)) {
      final h = historyHints[id]!;
      return tr(h[0], h[1], h[2]);
    }
    final who = RegExp(
      r'кім|кто|кем|who|автор',
      caseSensitive: false,
    ).hasMatch(prompt);
    final date = RegExp(
      r'жыл|ғасыр|қашан|когда|году|век|день|year|when|century',
      caseSensitive: false,
    ).hasMatch(prompt);
    return switch (kind) {
      HelpKind.hint =>
        date
            ? tr(
                'Оқиғаның алдында және кейін не болды? Уақыт аралығын тарылт.',
                'Какие события были до и после? Сузь промежуток времени.',
                'What came before and after? Narrow the time range.',
              )
            : who
            ? tr(
                'Адамның атын іздемей тұрып, оның атқарған ісін ата.',
                'Сначала определи роль человека и его занятие.',
                'Identify the person’s role and activity first.',
              )
            : tr(
                'Сұрақтағы негізгі ұғымды тап. Оны қай белгісі ажыратады?',
                'Выдели главное понятие. Какой признак отличает его от остальных?',
                'Identify the key concept. What distinguishes it?',
              ),
      HelpKind.steps => tr(
        'Нені табу керек: адам, зат, жер әлде уақыт? Сәйкес келмейтін нұсқаларды алып таста.',
        'Что ищем — человека, предмет, место или время? Отбрось варианты другой категории.',
        'Person, object, place or time? Eliminate other categories.',
      ),
      HelpKind.example =>
        date
            ? tr(
                'Мысалы, 1825 жыл 1801–1900 аралығында, яғни XIX ғасырда.',
                'Например, 1825 год попадает в интервал 1801–1900, значит это XIX век.',
                '1825 falls within 1801–1900, the 19th century.',
              )
            : tr(
                'Мысалы, «Қаланы кім басқарды?» дегенде алдымен лауазымды анықта, кейін есімдерді салыстыр.',
                'Например, в вопросе «Кто управлял городом?» сначала установи должность, затем сравни имена.',
                'For “Who governed the city?”, identify the office before comparing names.',
              ),
      _ => tr(
        'Тарихи деректі үш белгімен байланыстыр: кезең, орын, оқиға. Әр нұсқаны осы белгілермен салыстыр.',
        'Свяжи три признака — эпоху, место и событие. Проверь, какой вариант подходит по всем трём.',
        'Link period, location and event. Check each choice against all three.',
      ),
    };
  }
}

// Character n-gram nearest-neighbour classifier for short multilingual requests.
class TutorIntent {
  static const samples = {
    HelpKind.hint: [
      'подскажи',
      'подсказка',
      'дай намек',
      'помоги',
      'ишара',
      'көмектес',
      'көмек',
      'hint',
      'help',
    ],
    HelpKind.steps: [
      'с чего начать',
      'как решить',
      'первый шаг',
      'по шагам',
      'неден бастаймын',
      'қалай шығарамын',
      'қадам',
      'first step',
      'how to solve',
    ],
    HelpKind.example: [
      'приведи пример',
      'похожая задача',
      'другой пример',
      'мысал',
      'ұқсас есеп',
      'example',
    ],
    HelpKind.concept: [
      'объясни',
      'не понял',
      'поясни правило',
      'формула',
      'түсіндір',
      'түсінбедім',
      'explain',
      'why',
    ],
    HelpKind.review: [
      'ответ',
      'почему неправильно',
      'где ошибка',
      'разбор',
      'неге қате',
      'жауап',
      'талдау',
      'answer',
      'mistake',
    ],
  };
  static Set<String> grams(String input) {
    final cleaned = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zа-яёәғқңөұүһі0-9]+'), ' ')
        .trim();
    final s = '  $cleaned  ';
    return {for (int i = 0; i + 3 <= s.length; i++) s.substring(i, i + 3)};
  }

  static final vectors = [
    for (final e in samples.entries)
      for (final s in e.value) (e.key, grams(s)),
  ];
  static HelpKind? classify(String text) {
    final query = grams(text);
    double best = .47;
    HelpKind? match;
    for (final (kind, features) in vectors) {
      final similarity =
          query.intersection(features).length /
          math.sqrt(query.length * features.length);
      if (similarity > best) {
        match = kind;
        best = similarity;
      }
    }
    return match;
  }
}

const mathGuides = <String, List<String>>{
  'math-1': [
    "Әр жеңілдіктің негізі өзгереді.|Алғашқы бағадан бірінші жеңілдікті алып таста.|100 ₸ екі рет 10% арзандаса, 90 ₸, кейін 81 ₸ болады.",
    "У каждой скидки своя база.|Вычти первую скидку и примени вторую к остатку.|Две скидки по 10% превращают 100 ₸ в 90 ₸, затем в 81 ₸.",
    "Each discount has a new base.|Apply the second discount to the reduced price.|Two 10% discounts turn 100 into 90, then 81.",
  ],
  'math-2': [
    "Қатынас бөліктерді көрсетеді.|Бөліктерді қосып, жалпы көлемді қосындыға бөл.|1:3 қатынасында 80 мл қоспаның бір бөлігі 20 мл.",
    "Отношение задаёт число частей.|Сложи части и раздели объём на сумму.|При 1:3 одна часть смеси из 80 мл равна 20 мл.",
    "A ratio counts parts.|Divide the volume by the sum of parts.|At 1:3 one part of 80 ml is 20 ml.",
  ],
  'math-3': [
    "Аралық жылдамдықтар айырмасына қысқарады.|Бірінші пойыздың бастапқы артық қашықтығын тап.|12 км аралық 6 км/сағ айырмамен 2 сағатта жабылады.",
    "Разрыв уменьшается на разницу скоростей.|Найди отрыв при старте второго поезда. Время погони прибавь к его старту.|Отрыв 12 км при разнице 6 км/ч исчезнет за 2 часа.",
    "The gap shrinks at the speed difference.|Find the head start and add chase time to the later departure.|A 12 km lead at 6 km/h closes in 2 hours.",
  ],
  'math-4': [
    "«Емес» сөзіне назар аудар.|Қолайлы жағдайларды барлық жағдай санына бөл.|6 шардың 2-еуі ақ болса, ақ емес шардың ықтималдығы 4/6.",
    "Обрати внимание на «не».|Раздели число подходящих исходов на общее число.|Из 6 шаров 2 белых. Вероятность другого цвета — 4/6.",
    "Notice “not”.|Divide favorable outcomes by all outcomes.|If 2 of 6 balls are white, 4/6 are not.",
  ],
  'math-5': [
    "Орташа мән жалпы ұпайды табуға көмектеседі.|Мақсатты орташа мәнді тест санына көбейт те, жиналған ұпайды шегер.|Үш тестте орташа 8 үшін барлығы 24 ұпай керек.",
    "Среднее позволяет найти нужную сумму.|Умножь цель на число тестов и вычти уже набранные баллы.|Для среднего 8 за три теста нужна сумма 24.",
    "Use the average to get the target total.|Multiply the goal by the count and subtract existing scores.|An average of 8 over 3 tests needs 24 points.",
  ],
  'math-6': [
    "Жарты периметр екі көршілес қабырғаның қосындысы.|Енін x деп алып, ұзындығын x арқылы жаз. Ауданын көбейту арқылы тап.|Ені 3, ұзындығы 5 болса, аудан 15.",
    "Полупериметр равен сумме соседних сторон.|Обозначь ширину за x, вырази длину через x. Для площади перемножь стороны.|При сторонах 3 и 5 площадь равна 15.",
    "Half the perimeter is the sum of adjacent sides.|Write both sides using x. Multiply them for area.|Sides 3 and 5 give area 15.",
  ],
  'math-7': [
    "Шығын қашықтыққа пропорционал.|Алдымен бір километрге кететін отынды есепте.|100 км-ге 6 л болса, 50 км-ге 3 л.",
    "Расход пропорционален расстоянию.|Сначала найди расход на километр.|При 6 л на 100 км для 50 км нужно 3 л.",
    "Fuel scales with distance.|Find fuel per kilometre first.|At 6 L per 100 km, 50 km takes 3 L.",
  ],
  'math-8': [
    "Медиана реттелген қатардың ортасында.|Сандарды өсу ретімен жазып, екі шетінен жұптап сыз.|6, 2, 4 → 2, 4, 6. Медиана 4.",
    "Медиана находится в середине упорядоченного ряда.|Отсортируй числа и убирай по одному с каждого края.|6, 2, 4 → 2, 4, 6. Медиана 4.",
    "Median is the middle of a sorted list.|Sort and remove pairs from opposite ends.|6, 2, 4 → 2, 4, 6. Median 4.",
  ],
  'math-9': [
    "Жұмыс көлемі тұрақты.|Адам санын сағатқа көбейтіп, жаңа адам санына бөл.|4 адам 2 сағат істеген жұмысты бір адам 8 сағатта істейді.",
    "Объём работы постоянен.|Умножь число рабочих на часы и раздели на новое число рабочих.|4 человека за 2 часа выполнят работу одного за 8 часов.",
    "Work stays fixed.|Divide total worker-hours by the new team size.|4 workers for 2 hours equal 1 worker for 8.",
  ],
  'math-10': [
    "Қайтарым төлем мен құнның айырмасы.|Әр бағаны санына көбейтіп, шығындарды қос.|500 ₸ беріп, 150 ₸-ден екі зат алсаң, 200 ₸ қалады.",
    "Сдача равна разнице оплаты и стоимости.|Умножь каждую цену на количество и сложи расходы.|Из 500 ₸ после двух покупок по 150 ₸ останется 200 ₸.",
    "Change is payment minus cost.|Multiply each price by the quantity and add the costs.|Pay 500 for two items at 150 and get 200 back.",
  ],
};

const historyHints = {
  'his-1': [
    "Екі сұлтанның Шу өңіріне көшуін еске түсір. Есімдерді де, кезеңді де тексер.",
    "Вспомни переселение двух султанов в долину Чу. Проверь и имена, и период.",
    "Recall the two sultans who moved to the Chu valley. Check names and period.",
  ],
  'his-2': [
    "Билермен бірге заңды жүйелеген ханды ізде. Оның билігі екі ғасырды қамтыды.",
    "Ищи правителя, чьё правление пришлось на рубеж XVII и XVIII веков.",
    "Look for a reign spanning the turn of the 18th century.",
  ],
  'his-3': [
    "Ясы қаласының кейінгі атауын еске түсір.",
    "Вспомни более позднее название города Ясы.",
    "Recall the later name of Yasi.",
  ],
  'his-4': [
    "Мәтіннен екінші жалпықазақ съезі туралы сөйлемді тап.",
    "Найди в тексте строку о втором Всеказахском съезде.",
    "Find the sentence about the second All-Kazakh Congress.",
  ],
  'his-5': [
    "Мәтінде төраға сайланған тұсты тап. Үміткер мен жеңімпазды ажырат.",
    "Найди в тексте результаты выборов. Различай кандидата и победителя.",
    "Locate the election result. Distinguish candidates from the winner.",
  ],
  'his-6': [
    "Есік қаласын картадан елдің оңтүстік-шығысынан ізде.",
    "Мысленно найди город Есик на юго-востоке страны.",
    "Locate Esik in the southeast.",
  ],
  'his-7': [
    "Қасым ханның билік құрған жылдарын ғасырға айналдыр.",
    "Переведи годы правления Касыма в номер века.",
    "Convert the reign of Kasym to a century.",
  ],
  'his-8': [
    "Халықтың босып көшуін сипаттайтын тіркесті ізде.",
    "Ищи выражение, описывающее массовое бегство людей.",
    "Look for a phrase describing mass displacement.",
  ],
  'his-9': [
    "Жәңгір хан өмір сүрген ғасырды анықта. Оны XVIII ғасыр шайқастарымен шатастырма.",
    "Определи век Жангира. Отдели эту битву от сражений XVIII века.",
    "Distinguish Zhangir’s battle from 18th-century conflicts.",
  ],
  'his-10': [
    "Көтеріліс басшысы кейін хан сайланғанын еске түсір.",
    "Вспомни, кто из предводителей восстаний позже был избран ханом.",
    "Which rebel leader was later elected khan?",
  ],
  'his-11': [
    "«Кел, балалар, оқылық!» өлеңін еске түсір.",
    "Вспомни автора стихотворения «Кел, балалар, оқылық!».",
    "Recall the poet who invited children to study.",
  ],
  'his-12': [
    "Семей өңіріндегі ақынның философиялық прозасын еске түсір.",
    "Вспомни поэта из Семипалатинского региона, писавшего философскую прозу.",
    "Think of a poet from the Semey region who wrote philosophical prose.",
  ],
  'his-13': [
    "Жарлық Бірінші дүниежүзілік соғыс кезінде шықты.",
    "Указ вышел во время Первой мировой войны.",
    "The decree came during World War I.",
  ],
  'his-14': [
    "Ғарышкерлер күнін және алғашқы жасанды серіктің ұшуын ажырат.",
    "Вспомни День космонавтики. Не путай полёт человека с запуском спутника.",
    "Distinguish the first human flight from the first satellite launch.",
  ],
  'his-15': [
    "Егемендік декларациясы мен тәуелсіздік туралы заң екі бөлек құжат.",
    "Отличай Декларацию о суверенитете от закона о независимости.",
    "Distinguish sovereignty from independence.",
  ],
  'his-16': [
    "Соңғы сынақ пен полигонды жабу туралы жарлық әр жылдары болды.",
    "Последнее испытание и указ о закрытии — разные события.",
    "Separate the final test from the closure decree.",
  ],
  'his-17': [
    "Алғашқы Конституция мен референдумда қабылданған нұсқаны ажырат.",
    "Различай первую Конституцию после независимости и документ, принятый референдумом.",
    "Distinguish the first post-independence constitution from the referendum.",
  ],
  'his-18': [
    "Ұлттық валюта күнін еске түсір. Теңге тәуелсіздік жарияланғаннан кейін шықты.",
    "Вспомни День национальной валюты. Тенге появился после независимости.",
    "Recall National Currency Day, after independence.",
  ],
  'his-19': [
    "Тәуелсіздік жарияланғаннан кейінгі алғашқы халықаралық қадамдарды еске түсір.",
    "Рассмотри первые дипломатические шаги после провозглашения независимости.",
    "Consider the first diplomatic steps following independence.",
  ],
  'his-20': [
    "Астананы көшіру мен қаланың атауын өзгерту екі бөлек оқиға.",
    "Не путай перенос столицы с переименованием города.",
    "Separate the capital move from the city renaming.",
  ],
};
