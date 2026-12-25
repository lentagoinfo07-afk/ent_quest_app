import 'barys_screen.dart';
import '../services/barys_tutor.dart';
import '../widgets/tutor_button.dart';
import '../widgets/tactile_widgets.dart';
import '../widgets/option_button.dart';
import '../widgets/barys_mascot.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';

class History5Screen extends StatefulWidget {
  const History5Screen({super.key, required this.controller});
  final QadamController controller;
  @override
  State<History5Screen> createState() => _History5ScreenState();
}

class _History5ScreenState extends State<History5Screen> {
  bool get kk => widget.controller.lang == 'kk';
  late final book = rootBundle
      .loadString(
        kk ? 'assets/data/history5_kk.json' : 'assets/data/history5.json',
      )
      .then((raw) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (mounted) {
          widget.controller.restoreHistory5Topics({
            for (final item in data['items'] as List)
              item['number'] as String: (item['quiz'] as List).length,
          });
        }
        return data;
      });
  String query = '';
  bool remaining = false;

  bool matches(Map<String, dynamic> item) {
    final number = int.tryParse(query.replaceAll('§', '').trim());
    if (number != null) {
      final limits = (item['number'] as String).split('–').map(int.parse);
      return number >= limits.first && number <= limits.last;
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

  void start(String title, List<_Question> questions) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => _Test(
          controller: widget.controller,
          title: title,
          questions: questions,
        ),
      ),
    );
  }

  void openTopic(Map<String, dynamic> topic, List<_Question> quiz) {
    final c = widget.controller;
    final qc = context.qc;
    final String number = topic['number'];

    final read = c.studiedHistory5.contains(number);
    final score = quiz.where((q) => c.history5Answers[q.id] == true).length;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: qc.surface,
      constraints: const BoxConstraints(maxWidth: 460),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: qc.historySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '§ $number',
                      style: monoStyle(size: 14, color: qc.history),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      kk ? "${topic['page']}-бет" : "Стр. ${topic['page']}",
                      style: TextStyle(color: qc.inkMuted),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheet),
                    tooltip: MaterialLocalizations.of(sheet).closeButtonTooltip,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                topic['title'],
                style: TextStyle(
                  fontSize: 23,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: qc.ink,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: qc.canvas,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic['question'],
                      style: TextStyle(
                        color: qc.ink,
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topic['answer'],
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: qc.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(
                    read ? Icons.check_circle_rounded : Icons.quiz_outlined,
                    size: 19,
                    color: read ? qc.accent : qc.inkMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      read
                          ? (kk ? 'Оқылды' : 'Прочитано')
                          : (kk
                                ? 'Тест аяқталғанда «Оқылды» белгісі қойылады'
                                : 'После теста параграф отметится как прочитанный'),
                      style: TextStyle(
                        fontSize: 13,
                        color: read ? qc.accentInk : qc.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (read)
                    Text(
                      kk
                          ? 'Дұрыс: $score/${quiz.length}'
                          : 'Верно: $score/${quiz.length}',
                      style: monoStyle(size: 13, color: qc.inkMuted),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (!c.mockActive)
                TextButton.icon(
                  icon: const BarysMascot(
                    mood: BarysMood.greeting,
                    size: 32,
                    interactive: false,
                  ),
                  label: Text(kk ? 'Барыстан сұра' : 'Спросить Барыса'),
                  onPressed: () {
                    Navigator.pop(sheet);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            BarysScreen(controller: c, topic: 'p:$number'),
                      ),
                    );
                  },
                ),
              TactileButton(
                lipHeight: 0,
                backgroundColor: qc.accent,
                lipColor: qc.accentLip,
                onPressed: () {
                  Navigator.pop(sheet);
                  start('§ $number', quiz);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      read ? Icons.replay_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        read
                            ? (kk ? 'Қайта тапсыру' : 'Пройти ещё раз')
                            : (kk ? 'Тестті бастау' : 'Начать тест'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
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
                        kk
                            ? 'Қазақстан тарихы · 5-сынып'
                            : 'История Казахстана · 5 класс',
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
                              hintText: kk ? '§ немесе тақырып' : '§ или тема',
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
                      final bank = [
                        for (final t in all)
                          for (final e in (t['quiz'] as List).indexed)
                            _Question(
                              t['number'],
                              t['chapter'],
                              t['answer'],
                              e.$1,
                              (t['quiz'] as List).length,
                              e.$2,
                            ),
                      ];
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
                                    boxShadow: [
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
                                          kk ? '5-сынып' : '5 класс',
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
                                        kk ? 'Параграфтар' : 'Параграфы',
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
                                                onTap: () =>
                                                    start('§ $number', quiz),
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
                                                      openTopic(t, quiz),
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
                                                            '§ $number',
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

class _Action extends StatelessWidget {
  const _Action(this.label, this.onPressed);
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => TactileButton(
    backgroundColor: context.qc.accent,
    lipColor: context.qc.accentLip,
    onPressed: onPressed,
    child: Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: onPressed == null ? context.qc.inkMuted : Colors.white,
      ),
    ),
  );
}

class _Question {
  _Question(
    this.number,
    this.chapter,
    this.explanation,
    this.index,
    this.total,
    Map<String, dynamic> data,
  ) : id = '$number:$index',
      prompt = data['prompt'],
      correct = data['correct'],
      options = List<String>.from(data['options']);
  final int index, total;
  final String number, chapter, id, prompt, correct, explanation;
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
    final qc = context.qc;
    final total = questions.length;
    final kk = widget.controller.lang == "kk";
    if (index == total) {
      return _Results(
        controller: widget.controller,
        kk: kk,
        title: widget.title,
        total: total,
        wrong: wrong,
        picked: picked,
        retry: () => setState(() => prepare(wrong)),
        restart: () => setState(() => prepare(widget.questions)),
      );
    }
    final q = questions[index];
    final checked = choice != null;
    final right = checked && choice == q.correct;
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
                    const CloseButton(),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          TweenAnimationBuilder<double>(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 300),
                            tween: Tween(
                              begin: 0,
                              end: (index + (checked ? 1 : 0)) / total,
                            ),
                            builder: (_, value, child) =>
                                LinearProgressIndicator(
                                  value: value,
                                  color: qc.history,
                                  backgroundColor: qc.surfaceSoft,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        '${index + 1} / $total',
                        style: monoStyle(size: 12, color: qc.inkMuted),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    key: ValueKey(q.id),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: qc.historySoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            kk
                                ? 'Қазақстан тарихы · § ${q.number}'
                                : 'История Казахстана · § ${q.number}',
                            style: TextStyle(
                              color: qc.history,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        q.prompt,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final (i, option) in q.options.indexed) ...[
                        OptionButton(
                          index: i,
                          label: option,
                          selected: !checked && selected == option,
                          isCorrectAnswer: checked && option == q.correct,
                          isWrongPicked: checked && !right && choice == option,
                          onTap: checked
                              ? null
                              : () => setState(() => selected = option),
                        ),
                        const SizedBox(height: 11),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: checked
                        ? (right ? qc.accentSoft : qc.dangerSoft)
                        : qc.surface,
                    border: Border(top: BorderSide(color: qc.border)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (checked) ...[
                        Row(
                          children: [
                            BarysMascot(
                              mood: right
                                  ? BarysMood.celebrating
                                  : BarysMood.sad,
                              size: 56,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                right
                                    ? (kk ? 'Дұрыс!' : 'Верно!')
                                    : (kk
                                          ? 'Дұрыс жауап — ${q.correct}'
                                          : 'Правильный ответ — ${q.correct}'),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: right ? qc.accentInk : qc.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      TutorButton(
                        widget.controller,
                        TutorTask(
                          subject: 'history',
                          id: q.id,
                          lang: kk ? 'kk' : 'ru',
                          prompt: q.prompt,
                          correct: checked ? q.correct : null,
                          picked: checked ? choice : null,
                          explanation: checked ? q.explanation : null,
                        ),
                      ).beside(
                        !checked
                            ? _Action(
                                kk ? 'Тексеру' : 'Проверить',
                                selected == null
                                    ? null
                                    : () => answer(q, selected!),
                              )
                            : _Action(
                                index + 1 == total
                                    ? (kk ? 'Нәтижені көру' : 'Результат')
                                    : (kk ? 'Келесі' : 'Дальше'),
                                () => setState(() {
                                  index++;
                                  selected = null;
                                  choice = null;
                                }),
                              ),
                      ),
                    ],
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

class _Results extends StatelessWidget {
  final QadamController controller;
  const _Results({
    required this.controller,
    required this.kk,
    required this.title,
    required this.total,
    required this.wrong,
    required this.picked,
    required this.retry,
    required this.restart,
  });
  final bool kk;
  final String title;
  final int total;
  final List<_Question> wrong;
  final Map<String, String> picked;
  final VoidCallback retry, restart;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final score = total - wrong.length;
    final perfect = wrong.isEmpty;
    final still = MediaQuery.disableAnimationsOf(context);
    void close() => Navigator.pop(context);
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
                        kk ? 'Тест нәтижесі' : 'Результат теста',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: qc.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 16, 14, 19),
                        decoration: BoxDecoration(
                          color: qc.history,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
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
                                            ? 'Дұрыс жауаптар'
                                            : 'Верных ответов',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      FittedBox(
                                        child: Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: '$score',
                                                style: const TextStyle(
                                                  fontSize: 52,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              TextSpan(
                                                text: ' / $total',
                                                style: const TextStyle(
                                                  fontSize: 27,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white70,
                                                ),
                                              ),
                                            ],
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            height: 1.12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        perfect
                                            ? (kk ? 'Тамаша!' : 'Без ошибок!')
                                            : (kk
                                                  ? 'Қате саны: ${wrong.length}'
                                                  : 'Ошибок: ${wrong.length}'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BarysMascot(
                                  mood: perfect
                                      ? BarysMood.celebrating
                                      : BarysMood.greeting,
                                  size: 118,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TweenAnimationBuilder<double>(
                              duration: still
                                  ? Duration.zero
                                  : const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              tween: Tween(begin: 0, end: score / total),
                              builder: (_, value, child) =>
                                  LinearProgressIndicator(
                                    value: value,
                                    color: Colors.white,
                                    backgroundColor: Colors.white24,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      if (!perfect)
                        Text(
                          kk ? 'Қателерді талдау' : 'Разбор ошибок',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      for (final error in wrong)
                        Container(
                          margin: const EdgeInsets.only(top: 14, bottom: 4),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: qc.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: qc.border, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: qc.borderStrong,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '§ ${error.number}',
                                style: monoStyle(size: 12, color: qc.history),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                error.prompt,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (final correct in [false, true])
                                Container(
                                  margin: const EdgeInsets.only(top: 7),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: correct
                                        ? qc.accentSoft
                                        : qc.dangerSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        correct
                                            ? Icons.check_circle_rounded
                                            : Icons.cancel_rounded,
                                        color: correct ? qc.accent : qc.danger,
                                        size: 21,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              correct
                                                  ? (kk
                                                        ? 'Дұрыс жауап'
                                                        : 'Правильный ответ')
                                                  : (kk
                                                        ? 'Сенің жауабың'
                                                        : 'Ваш ответ'),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: qc.inkMuted,
                                              ),
                                            ),
                                            Text(
                                              correct
                                                  ? error.correct
                                                  : picked[error.id]!,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              TutorButton(
                                controller,
                                TutorTask(
                                  subject: 'history',
                                  id: error.id,
                                  lang: kk ? 'kk' : 'ru',
                                  prompt: error.prompt,
                                  correct: error.correct,
                                  picked: picked[error.id],
                                  explanation: error.explanation,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (perfect)
                        Center(
                          child: Icon(
                            Icons.emoji_events_rounded,
                            color: qc.amber,
                            size: 72,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: qc.surface,
                    border: Border(top: BorderSide(color: qc.border)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Action(
                        perfect
                            ? (kk ? 'Параграфтарға оралу' : 'К параграфам')
                            : (kk
                                  ? 'Қателерді қайталау · ${wrong.length}'
                                  : 'Повторить ошибки · ${wrong.length}'),
                        perfect ? close : retry,
                      ),
                      const SizedBox(height: 8),
                      TactileButton(
                        onPressed: restart,
                        backgroundColor: qc.surface,
                        lipColor: qc.borderStrong,
                        borderColor: qc.border,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.replay_rounded, size: 19),
                            const SizedBox(width: 8),
                            Text(
                              kk ? 'Қайта тапсыру' : 'Пройти заново',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
