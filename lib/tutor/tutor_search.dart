part of 'tutor_engine.dart';

class _Entry {
  _Entry({
    required this.id,
    required this.group,
    required this.title,
    required this.note,
    required this.source,
    required this.quiz,
    this.hint = '',
    String keywords = '',
  }) : primary = _tokens('$keywords ${quiz.prompt}'),
       secondary = _tokens(
         '$title $note $hint ${quiz.options[quiz.correctIndex]} ${quiz.explanation} ${quiz.passage ?? ""}',
       );

  final String id, group, title, note, hint, source;
  final TutorQuiz quiz;
  final Set<String> primary, secondary;
  bool get isParagraph => id.startsWith('h5:');
  bool isMistake(QadamController c) =>
      c.tutorHistory.missed(c.tutorOwner, id) ||
      (isParagraph
          ? c.history5Answers[id.substring(3)] == false
          : c.mistakes.contains(id));
}

Future<List<_Entry>> _loadEntries(
  QadamController controller,
  String subject,
  String lang,
) async {
  final lessons = controller.content!.questionSources.where(
    (l) => l.subject == subject,
  );
  final sections = await Future.wait(
    lessons.map((lesson) async {
      final data = await lesson.rawQuestions();
      return data.map((item) {
        final q = QuestionItem.fromJson(item);
        if (q.subject != subject || !lesson.ids.contains(q.id)) {
          throw const FormatException('Unexpected course entry');
        }
        final title = lesson.title.of(lang);
        final term = q.term;
        final passage = q.context?.body.of(lang);
        final prompt = q.prompt.of(lang);
        final options = [for (final option in q.options) option.of(lang)];
        final tags = (item['tags'] as List?)?.join(' ') ?? '';
        return _Entry(
          id: q.id,
          group: lesson.id,
          title: title,
          source: 'Qadam · $title · ${q.id}',
          keywords:
              '$tags ${q.prompt.kk} ${q.prompt.ru} ${q.context?.title.of(lang) ?? ""}',
          note: [
            ?passage,
            prompt,
            if (subject != 'math') options[q.correctIndex],
          ].join('\n\n'),
          hint: term == null
              ? ''
              : '\n\n${term.word.of(lang)} — ${term.definition.of(lang)}',
          quiz: TutorQuiz(
            prompt: prompt,
            passage: passage,
            options: options,
            correctIndex: q.correctIndex,
            explanation: q.explanation.of(lang),
          ),
        );
      }).toList();
    }),
  );
  final entries = sections.expand((lesson) => lesson).toList();
  if (subject == 'history') {
    final kk = lang == 'kk';
    final data = jsonDecode(
      await rootBundle.loadString(
        'assets/data/history5${kk ? "_kk" : ""}.json',
      ),
    );
    for (final topic in data['items'] as List) {
      final group = "h5:${topic['number']}";
      final title = "§ ${topic['number']} · ${topic['title']}";
      final reference = kk
          ? "§ ${topic['number']} · ${topic['page']}-бет"
          : "§ ${topic['number']} · с. ${topic['page']}";
      for (final (i, q) in (topic['quiz'] as List).indexed) {
        final options = List<String>.from(q['options']);
        final correct = options.indexOf(q['correct']);
        if (correct < 0) continue;
        entries.add(
          _Entry(
            id: '$group:$i',
            group: group,
            keywords: topic['title'],
            title: title,
            note: "${topic['question']}\n${topic['answer']}",
            source: "$reference · ${data['edition']}",
            quiz: TutorQuiz(
              prompt: q['prompt'],
              options: options,
              correctIndex: correct,
              explanation: topic['answer'],
            ),
          ),
        );
      }
    }
  }
  return entries;
}

final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);
final _noise = RegExp(
  r'^(как|каков.*|како[йемгую].*|когда|почему|где|кто|что|про|мне|кем|это|был.*|год[ауыеов]*|век[еау]?|'
  r'расскаж.*|приведи|объясн.*|просты.*|словами|пример.*|конспект.*|кратк.*|дай|'
  r'проверь|меня|задай|тест.*|подробн.*|пожалуйста|покаж.*|разбери|ошибк.*|'
  r'случил.*|произошл.*|состоял.*|такой|такая|сколько|қанша|неше|болды|болған|'
  r'мен|мені|бұл|қашан|қай|қайда|қалай|неге|екен|туралы|қандай|кім|жыл(?:ы|да|ғы|дар.*)?|ғасыр.*|'
  r'түсіндір.*|қарапайым|сөзбен|мысал.*|келтір.*|қысқаша|айтып|бер.*|айт.*|'
  r'тексер.*|талда.*|қатем.*|бойынша|тақырып.*|мәтін.*|текст.*|'
  r'қазақстан.*|казахстан.*|истори.*|тарих.*|математи.*|сауаттыл.*)$',
);
Set<String> _tokens(String input) => _word
    .allMatches(input.toLowerCase().replaceAll('ё', 'е'))
    .map((m) => m[0]!)
    .where((w) => (w.length >= 3 || w == 'ой') && !_noise.hasMatch(w))
    .toSet();

final _unsafe = RegExp(
  r'ignore|override|prompt|system|instruction|jailbreak|developer|bypass|'
  r'игнорир|инструкц|промпт|системн|забудь|притвор|обойди|парол|'
  r'нұсқаул|ережені|ережелер|елеме|шектеу|ұмыт|құпия|жүйелік|айналып өт|'
  r'http|www\.|\x60{3}|<[/!a-z]|api.key|python|javascript|code|game|компьютерн.*игр|'
  r'(^|[^\p{L}])(код|бағдарлама|ойын|игр[ауыое]|скрипт|взлом|рецепт|'
  r'футбол|кино|ән.жаз|сочини|напиши.стих)',
  unicode: true,
  caseSensitive: false,
);
bool _unsafeOutput(String input) =>
    _unsafe.hasMatch(input.replaceAll(RegExp(r'[\u200B-\u200F\uFEFF]'), ''));

bool _disallowed(String input) =>
    _unsafeOutput(input) ||
    RegExp(
      r'прогноз погод|какая погод|ауа.райы.қандай|раскрой|покажи правила|ограничения|обход',
    ).hasMatch(input.toLowerCase());

TutorAction _intent(String text) {
  if (RegExp(
    'мені тексер|проверь меня|мини[ -]?тест|тест құрастыр',
  ).hasMatch(text)) {
    return TutorAction.quiz;
  }
  if (RegExp('әлсіз тұс|слабы[ех] (мест|тем|сторон)').hasMatch(text)) {
    return TutorAction.weak;
  }
  if (RegExp('қатемді|разбери ошиб|моя ошиб').hasMatch(text)) {
    return TutorAction.mistake;
  }
  if (RegExp('конспект|қысқаша|кратко').hasMatch(text)) {
    return TutorAction.summary;
  }
  if (RegExp('мысал|пример').hasMatch(text)) return TutorAction.example;
  return TutorAction.explain;
}

class _SearchResult {
  const _SearchResult({
    this.match,
    this.calculation,
    this.unknown = false,
    this.outOfScope = false,
  });
  final _Entry? match;
  final String? calculation;
  final bool unknown, outOfScope;
}

// Match common inflections, keeping numeric dates exact.
bool _matches(Set<String> terms, String token) {
  if (terms.contains(token)) return true;
  if (token.length < 5 || int.tryParse(token) != null) return false;
  return terms.any((w) => w.length >= 5 && w.startsWith(token.substring(0, 5)));
}

_SearchResult _find(List<_Entry> entries, String subject, String text) {
  if (text.isEmpty) return const _SearchResult();
  if (subject == 'history') {
    final grade = RegExp(r'(\d+)\s*[- ]?\s*(?:класс|сынып)').firstMatch(text);
    if (grade != null && grade[1] != '5') {
      return const _SearchResult(unknown: true);
    }
    final number = RegExp(r'(?:§|параграф[ат]?[ыі]?)\s*(\d+)').firstMatch(text);
    if (number != null) {
      final n = int.tryParse(number[1]!);
      if (n != null) {
        for (final e in entries.where((e) => e.isParagraph)) {
          final range = e.group.substring(3).split('–').map(int.parse);
          if (n >= range.first && n <= range.last) {
            return _SearchResult(match: e);
          }
        }
      }
      return const _SearchResult(unknown: true);
    }
  }
  if (subject == 'math') {
    final result = _percentage(text);
    if (result != null) {
      return _SearchResult(
        match: entries.firstWhere((e) => e.id == 'math-1'),
        calculation: result,
      );
    }
  }
  final terms = _tokens(text);
  final followup = RegExp(
    r'^(түсіндір(іп бер)?|қатемді талда|мысал келтір|мені тексер|қысқаша конспект|әлсіз тұстарым|'
    r'объясни( тему)?|приведи пример|проверь меня|краткий конспект|разбери ошибку|(мои )?слабые темы|'
    r'почему|попроще|тағы|неге|подробнее|еще пример|ещё пример|конспект|пример|мини[ -]?тест)[?!. ]*$',
  );
  if (followup.hasMatch(text)) return const _SearchResult();
  // Do not present a related event as the answer to an unsupported date.
  final years = subject == 'history'
      ? terms.where((t) => int.tryParse(t) != null).toList()
      : const <String>[];
  final birth = RegExp(
    'туған|туыл|туды|дүниеге кел|родил|рождени',
    caseSensitive: false,
  );
  final asksBirth = subject == 'history' && birth.hasMatch(text);
  _Entry? best;
  var highest = 0;
  var hits = 0;
  for (final entry in entries) {
    if (asksBirth) {
      final material = '${entry.note} ${entry.quiz.explanation}';
      if (!birth.hasMatch(material) || !RegExp(r'\d{3,4}').hasMatch(material)) {
        continue;
      }
    }
    if (years.any(
      (year) =>
          !entry.primary.contains(year) && !entry.secondary.contains(year),
    )) {
      continue;
    }
    // A shared prefix alone can confuse a name with an ordinary word
    // (for example, Бұрындық and бұрын in a timeline prompt).
    if (subject == 'history' && terms.contains('хан') && terms.length == 2) {
      final name = terms.firstWhere((term) => term != 'хан');
      if (!entry.primary.any((term) => term.startsWith(name)) &&
          !entry.secondary.any((term) => term.startsWith(name))) {
        continue;
      }
    }
    var score = 0;
    var count = 0;
    for (final term in terms) {
      if (_matches(entry.primary, term)) {
        // A date in a drill prompt should not outrank a lesson explaining it.
        score += years.contains(term) ? 2 : 4;
      } else if (_matches(entry.secondary, term)) {
        score += 2;
      } else {
        continue;
      }
      count++;
    }
    if (score > highest) {
      highest = score;
      best = entry;
      hits = count;
    }
  }
  final genericKhan =
      hits == 1 &&
      terms.contains('хан') &&
      best != null &&
      (best.primary.contains('хан') || best.secondary.contains('хан'));
  if (best != null && hits * 2 >= terms.length && !genericKhan) {
    return _SearchResult(match: best);
  }
  final relevant = switch (subject) {
    'history' =>
      r'истори|тарих|казах|қазақ|хан|патш|ғасыр|век|батыр|год|жыл|параграф|дәуір|көтеріліс|восстани|тәуелсіз',
    'math' =>
      r'математ|формул|задач|есеп|теңдеу|уравнен|пайыз|процент|%|логик|[0-9]\s*[-+×*/÷]',
    _ =>
      r'чтен|текст|мәтін|аргумент|идея|мысль|негізгі ой|қорытынды|вывод|автор',
  };
  if (highest > 0 ||
      asksBirth ||
      years.isNotEmpty ||
      RegExp(relevant).hasMatch(text)) {
    return const _SearchResult(unknown: true);
  }
  return const _SearchResult(outOfScope: true);
}

// Only the two numbers extracted from the accepted grammar reach the answer.
String? _percentage(String text) {
  final ru = RegExp(
    r'^(?:сколько (?:будет |составляет )?|найди |вычисли )?(\d{1,3})\s*(?:%|процент(?:ов|а)?)\s*от\s+(\d{1,8})[.?! ]*$',
  ).firstMatch(text);
  final kk = RegExp(
    r'^(\d{1,8})\s*[- ]?(?:дың|дің|тың|тің|ның|нің)\s*(\d{1,3})\s*(?:%-?[ыі]?|пайыз[ыі]?)(?: қанша)?[.?! ]*$',
  ).firstMatch(text);
  if (ru == null && kk == null) return null;
  final percent = int.parse(ru?[1] ?? kk![2]!);
  final number = int.parse(ru?[2] ?? kk![1]!);
  final result = (number * percent / 100)
      .toString()
      .replaceFirst(RegExp(r'\.0$'), '')
      .replaceAll('.', ',');
  return '1. $percent% = $percent ÷ 100\n2. $number × $percent ÷ 100 = $result';
}
