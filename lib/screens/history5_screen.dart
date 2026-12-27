import '../data/i18n.dart';
import '../data/history_topics.dart';
import '../widgets/tactile_widgets.dart';
import '../widgets/lesson_runner.dart';
import '../data/models.dart';
import '../widgets/lesson_results.dart';
import 'study.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';

Future<Map<String, dynamic>> loadHistoryBook(
  QadamController controller,
  bool kk,
  bool Function() active,
) async {
  final data = await historyBook(controller.content!, kk);
  final counts = <String, int>{};
  for (final topic in data['items'] as List) {
    topic['lessonNumber'] = counts.update(
      topic['chapter'],
      (n) => n + 1,
      ifAbsent: () => 1,
    );
  }
  if (active()) {
    controller.restoreHistory5Topics({
      for (final item in data['items'] as List)
        item['number'] as String: (item['quiz'] as List).length,
    });
  }
  return data;
}

List<_Question> _topicQuiz(Map<String, dynamic> t) => [
  for (final e in (t['quiz'] as List).indexed)
    _Question(
      t['number'],
      t['lessonNumber'],
      t['chapter'],
      e.$1,
      (t['quiz'] as List).length,
      e.$2,
      t['answer'],
    ),
];
void _startTest(
  BuildContext context,
  QadamController controller,
  String title,
  List<_Question> questions,
) {
  final flat = FlatControls.of(context);
  final test = _Test(
    controller: controller,
    title: title,
    questions: questions,
  );
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => flat ? FlatControls(child: test) : test,
    ),
  );
}

void openHistoryTopic(
  BuildContext context,
  QadamController c,
  Map<String, dynamic> topic,
) {
  final kk = c.lang == 'kk';
  final quiz = _topicQuiz(topic);
  final String number = topic['number'];

  final media =
      c.historyMedia[historyMediaId(number)]?['media']?[kk ? 'kk' : 'ru'];
  final description = (media?['description'] as String?)?.trim() ?? '';
  final read = c.studiedHistory5.contains(number);
  final score = quiz.where((q) => c.history5Answers[q.id] == true).length;
  final flat = FlatControls.of(context);
  final test = _Test(controller: c, title: topic['title'], questions: quiz);
  final lesson = StudyPage(
    lang: kk ? 'kk' : 'ru',
    subject: 'history',
    heading: topic['title'],
    label: AppCopy.lessonNum(c.lang, topic['lessonNumber']),
    video: media?['video'] ?? '',
    count: quiz.length,
    repeat: read,
    blocks: [
      if (description.isNotEmpty)
        (kk ? 'Негізгі ақпарат' : 'Основной материал', description),
      if (description != topic['answer'])
        (topic['question'] as String, topic['answer'] as String),
      if (topic['caseBody'] != null)
        (topic['caseTitle'] as String, topic['caseBody'] as String),
    ],
    quiz: flat ? FlatControls(child: test) : test,
    afterNotes: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AskBarysButton(
          controller: c,
          subject: 'history',
          contextId: topic['contextId'] ?? 'h5:$number',
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              read ? Icons.check_circle_rounded : Icons.quiz_outlined,
              size: 19,
              color: context.qc.accentInk,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                read
                    ? (kk
                          ? 'Оқылды · Дұрыс жауаптар: $score/${quiz.length}'
                          : 'Прочитано · Верно: $score/${quiz.length}')
                    : (kk
                          ? 'Тесттен кейін «Оқылды» белгісі қойылады.'
                          : 'После теста тема будет отмечена как прочитанная.'),
                style: TextStyle(fontSize: 13, color: context.qc.inkMuted),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => flat ? FlatControls(child: lesson) : lesson,
    ),
  );
}

class History5Screen extends StatefulWidget {
  const History5Screen({super.key, required this.controller});
  final QadamController controller;
  @override
  State<History5Screen> createState() => _History5ScreenState();
}

class _History5ScreenState extends State<History5Screen> {
  bool get kk => widget.controller.lang == 'kk';
  late final book = loadHistoryBook(widget.controller, kk, () => mounted);
  String query = '';
  bool remaining = false;

  bool matches(Map<String, dynamic> item) {
    final number = int.tryParse(query.trim());
    if (number != null) return item['lessonNumber'] == number;
    if (AppCopy.lessonNum(
          widget.controller.lang,
          item['lessonNumber'],
        ).toLowerCase() ==
        query) {
      return true;
    }
    return ['chapter', 'title', 'question', 'answer'].any(
      (key) => item[key]
          .toString()
          .toLowerCase()
          .replaceAll('ё', 'е')
          .contains(query),
    );
  }

  int chapterIndex = 0;
  bool searching = false;
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void start(String title, List<_Question> questions) =>
      _startTest(context, widget.controller, title, questions);
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final flat = FlatControls.of(context);
    final qc = context.qc;
    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                Row(
                  children: [
                    const BackButton(),
                    Expanded(
                      child: Text(
                        kk ? 'Қазақстан тарихы' : 'История Казахстана',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: kk ? 'Іздеу' : 'Поиск',
                      icon: Icon(
                        searching ? Icons.close : Icons.search_rounded,
                      ),
                      onPressed: () => setState(() {
                        searching = !searching;
                        query = '';
                        search.clear();
                        remaining = false;
                      }),
                    ),
                  ],
                ),
                if (searching)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: search,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: kk
                                  ? 'Сабақ нөмірі немесе тақырып'
                                  : 'Номер урока или тема',
                              filled: true,
                              fillColor: qc.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onChanged: (v) => setState(
                              () => query = v.trim().toLowerCase().replaceAll(
                                'ё',
                                'е',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          elevation: flat ? 0 : null,
                          pressElevation: flat ? 0 : null,
                          label: Text(kk ? 'Қалғаны' : 'Осталось'),
                          selected: remaining,
                          onSelected: (v) => setState(() => remaining = v),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: FutureBuilder(
                    future: book,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(kk ? 'Жүктеу қатесі' : 'Ошибка загрузки'),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final data = snapshot.requireData;
                      final all = (data['items'] as List)
                          .cast<Map<String, dynamic>>();
                      final chapters = all
                          .map((t) => t['chapter'] as String)
                          .toSet()
                          .toList();
                      final chapter = chapters[chapterIndex];
                      final bank = [for (final t in all) ..._topicQuiz(t)];
                      final test = bank
                          .where((q) => q.chapter == chapter)
                          .toList();
                      return ListenableBuilder(
                        listenable: c,
                        builder: (context, _) {
                          final done = c.studiedHistory5;
                          final errors = bank
                              .where((q) => c.history5Answers[q.id] == false)
                              .toList();
                          final topics = all
                              .where(
                                (t) => searching
                                    ? matches(t) &&
                                          (!remaining ||
                                              !done.contains(t['number']))
                                    : t['chapter'] == chapter,
                              )
                              .toList();
                          final read = topics
                              .where((t) => done.contains(t['number']))
                              .length;
                          return ListView(
                            key: ValueKey((
                              chapterIndex,
                              searching,
                              query,
                              remaining,
                            )),
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 30),
                            children: [
                              if (!searching) ...[
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: qc.history,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: flat
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: qc.historyLip,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  kk
                                                      ? '${chapterIndex + 1}-бөлім / ${chapters.length}'
                                                      : 'Раздел ${chapterIndex + 1} / ${chapters.length}',
                                                  style: monoStyle(
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(height: 7),
                                                Text(
                                                  chapter,
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    height: 1.15,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  kk
                                                      ? 'Оқылды  $read / ${topics.length}'
                                                      : 'Прочитано  $read / ${topics.length}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                LinearProgressIndicator(
                                                  value: read / topics.length,
                                                  color: Colors.white,
                                                  backgroundColor:
                                                      Colors.white30,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          const SizedBox(
                                            width: 90,
                                            height: 84,
                                            child: SubjectHeroSvg(
                                              subjectId: 'history',
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      TactileButton(
                                        backgroundColor: Colors.white,
                                        lipColor: qc.historyLip,
                                        onPressed: () => start(
                                          kk
                                              ? 'Бөлім тесті'
                                              : 'Тест по разделу',
                                          test,
                                        ),
                                        child: FittedBox(
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.play_arrow_rounded,
                                                color: qc.historyLip,
                                              ),
                                              Text(
                                                kk
                                                    ? 'Бөлім тесті · ${test.length} сұрақ'
                                                    : 'Тест по разделу · ${test.length}',
                                                style: TextStyle(
                                                  color: qc.historyLip,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TactileButton(
                                        backgroundColor: qc.surface,
                                        lipColor: qc.borderStrong,
                                        borderColor: qc.border,
                                        onPressed: () => start(
                                          kk
                                              ? 'Қазақстан тарихы'
                                              : 'История Казахстана',
                                          bank,
                                        ),
                                        child: FittedBox(
                                          child: Text(
                                            kk
                                                ? 'Барлық сұрақтар · ${bank.length}'
                                                : 'Весь курс · ${bank.length}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (errors.isNotEmpty) ...[
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TactileButton(
                                          backgroundColor: qc.dangerSoft,
                                          lipColor: qc.dangerLip,
                                          onPressed: () => start(
                                            kk ? 'Қателер' : 'Ошибки',
                                            errors,
                                          ),
                                          child: FittedBox(
                                            child: Text(
                                              kk
                                                  ? 'Қателер · ${errors.length}'
                                                  : 'Ошибки · ${errors.length}',
                                              style: TextStyle(
                                                color: qc.danger,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        kk ? 'Тақырыптар' : 'Темы',
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    TextButton.icon(
                                      icon: const Icon(Icons.list_rounded),
                                      label: Text(
                                        kk ? 'Бөлімдер' : 'Все разделы',
                                      ),
                                      onPressed: () =>
                                          showModalBottomSheet<void>(
                                            context: context,
                                            elevation: flat ? 0 : null,
                                            showDragHandle: true,
                                            builder: (sheet) => ListView(
                                              shrinkWrap: true,
                                              children: [
                                                for (final (i, name)
                                                    in chapters.indexed)
                                                  ListTile(
                                                    selected: i == chapterIndex,
                                                    leading: Text(
                                                      '${i + 1}',
                                                      style: monoStyle(
                                                        size: 14,
                                                        color: qc.history,
                                                      ),
                                                    ),
                                                    title: Text(name),
                                                    onTap: () {
                                                      Navigator.pop(sheet);
                                                      setState(
                                                        () => chapterIndex = i,
                                                      );
                                                    },
                                                  ),
                                              ],
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                              if (topics.isEmpty)
                                Center(
                                  child: Text(
                                    kk ? 'Ештеңе табылмады' : 'Совпадений нет',
                                  ),
                                ),
                              for (final (i, t) in topics.indexed)
                                Builder(
                                  builder: (_) {
                                    final number = t['number'];
                                    final quiz = bank
                                        .where((q) => q.number == number)
                                        .toList();
                                    final score = quiz
                                        .where(
                                          (q) =>
                                              c.history5Answers[q.id] == true,
                                        )
                                        .length;
                                    final complete = score == quiz.length;
                                    final shade = complete
                                        ? qc.accent
                                        : qc.history;
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        if (i + 1 < topics.length)
                                          Positioned(
                                            top: 36,
                                            width: 72,
                                            height: 86,
                                            child: CustomPaint(
                                              painter: ZigzagSegmentPainter(
                                                fromX: i.isEven ? 26 : 44,
                                                toX: i.isEven ? 44 : 26,
                                                color: qc.borderStrong,
                                              ),
                                            ),
                                          ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                            left: i.isEven ? 0 : 18,
                                            bottom: 14,
                                          ),
                                          child: Row(
                                            children: [
                                              TactileCircleNode(
                                                size: 52,
                                                color: shade,
                                                lipColor: complete
                                                    ? qc.accentLip
                                                    : qc.historyLip,
                                                icon: Icon(
                                                  complete
                                                      ? Icons.check_rounded
                                                      : Icons
                                                            .play_arrow_rounded,
                                                  color: Colors.white,
                                                ),
                                                onTap: () => start(
                                                  AppCopy.lessonNum(
                                                    c.lang,
                                                    t['lessonNumber'],
                                                  ),
                                                  quiz,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: TactileButton(
                                                  height: 76,
                                                  radius: 17,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                      ),
                                                  backgroundColor: qc.surface,
                                                  lipColor: qc.borderStrong,
                                                  borderColor: qc.border,
                                                  onPressed: () =>
                                                      openHistoryTopic(
                                                        context,
                                                        c,
                                                        t,
                                                      ),
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            AppCopy.lessonNum(
                                                              c.lang,
                                                              t['lessonNumber'],
                                                            ),
                                                            style: monoStyle(
                                                              size: 12,
                                                              color: shade,
                                                            ),
                                                          ),
                                                          if (done.contains(
                                                            number,
                                                          ))
                                                            Icon(
                                                              Icons
                                                                  .bookmark_rounded,
                                                              size: 16,
                                                              color: qc.accent,
                                                            ),
                                                          const Spacer(),
                                                          Text(
                                                            '$score / ${quiz.length}',
                                                            style: monoStyle(
                                                              size: 11,
                                                              color:
                                                                  qc.inkMuted,
                                                            ),
                                                          ),
                                                          Icon(
                                                            Icons.chevron_right,
                                                            size: 17,
                                                            color: qc.inkMuted,
                                                          ),
                                                        ],
                                                      ),
                                                      Text(
                                                        t['title'],
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          height: 1.16,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              Text(
                                (kk
                                        ? 'Ежелгі тарих дереккөзі · '
                                        : 'Источник по древней истории · ') +
                                    data['edition'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: qc.inkMuted,
                                  fontSize: 12,
                                ),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.copy, size: 16),
                                label: Text(
                                  kk
                                      ? 'Оқулық сілтемесін көшіру'
                                      : 'Скопировать ссылку на учебник',
                                ),
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: data['source']),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        elevation: flat ? 0 : null,
                                        content: Text(
                                          kk
                                              ? 'Сілтеме көшірілді'
                                              : 'Ссылка скопирована',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Question {
  _Question(
    this.number,
    this.lessonNumber,
    this.chapter,
    this.index,
    this.total,
    Map<String, dynamic> data,
    String notes,
  ) : explanation = data['explanation'] ?? notes,
      passage = data['passage'],
      passageTitle = data['passageTitle'],
      id = '$number:$index',
      contextId = data['contextId'],
      prompt = data['prompt'],
      correct = data['correct'],
      options = List<String>.from(data['options']);
  final int lessonNumber;
  final String explanation;
  final String? contextId, passage, passageTitle;
  QuestionItem asQuestion(String lang) {
    LocalizedText text(String value) => LocalizedText.fromJson({lang: value});
    return QuestionItem(
      id: contextId ?? 'h5:$id',
      subject: 'history',
      prompt: text(prompt),
      options: options.map(text).toList(),
      correctIndex: options.indexOf(correct),
      explanation: text(explanation),
      context: passage == null
          ? null
          : ContextExcerpt(
              title: text(passageTitle ?? chapter),
              body: text(passage!),
            ),
    );
  }

  final int index, total;
  final String number, chapter, id, prompt, correct;
  final List<String> options;
}

class _Test extends StatefulWidget {
  const _Test({
    required this.controller,
    required this.title,
    required this.questions,
  });
  final QadamController controller;
  final String title;
  final List<_Question> questions;
  @override
  State<_Test> createState() => _TestState();
}

class _TestState extends State<_Test> {
  late List<_Question> questions;
  bool reviewing = false;
  final wrong = <_Question>[];
  final picked = <String, String>{};
  int index = 0;
  String? choice;
  String? selected;

  @override
  void initState() {
    super.initState();
    prepare(widget.questions);
  }

  void prepare(List<_Question> source) {
    questions = List.of(source)..shuffle();
    for (final q in questions) {
      q.options.shuffle();
    }
    wrong.clear();
    picked.clear();
    index = 0;
    choice = null;
    selected = null;
  }

  void answer(_Question q, String value) {
    if (choice != null) return;
    final correct = value == q.correct;
    setState(() {
      choice = value;
      if (!correct) {
        wrong.add(q);
        picked[q.id] = value;
      }
    });
    widget.controller.answerHistory5(q.number, q.index, q.total, correct);
  }

  @override
  Widget build(BuildContext context) {
    final total = questions.length;
    if (index == total) {
      return LessonResults(
        controller: widget.controller,
        subject: 'history',
        title: widget.title,
        total: total,
        review: reviewing,
        errors: [
          for (final error in wrong)
            (
              question: error.asQuestion(widget.controller.lang),
              picked: picked[error.id]!,
            ),
        ],
        retry: () => setState(() {
          reviewing = true;
          prepare(wrong);
        }),
        restart: () => setState(() {
          reviewing = false;
          prepare(widget.questions);
        }),
      );
    }
    final q = questions[index];
    final controller = widget.controller;
    return LessonRunner(
      key: ValueKey(q.id),
      controller: controller,
      question: q.asQuestion(controller.lang),
      index: index,
      total: total,
      lessonNumber: q.lessonNumber,
      selected: selected == null ? null : q.options.indexOf(selected!),
      checked: choice != null,
      onSelect: (i) => setState(() => selected = q.options[i]),
      onCheck: () => answer(q, selected!),
      onNext: () => setState(() {
        index++;
        selected = null;
        choice = null;
      }),
    );
  }
}
