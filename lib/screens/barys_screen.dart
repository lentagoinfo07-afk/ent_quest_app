import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/i18n.dart';
import '../services/study_bank.dart';
import '../services/barys_tutor.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';

class BarysScreen extends StatefulWidget {
  const BarysScreen({super.key, required this.controller, this.topic});
  final QadamController controller;
  final String? topic;
  @override
  State<BarysScreen> createState() => _BarysScreenState();
}

class _BarysScreenState extends State<BarysScreen> {
  QadamController get c => widget.controller;
  late final owner = c.tutorKey;
  late final lang = c.lang == 'kk' ? 'kk' : 'ru';
  String tr(String kk, String ru) => lang == 'kk' ? kk : ru;
  final input = TextEditingController();
  final scroll = ScrollController();
  final log = <Map<String, String>>[];
  List<StudyTopic> bank = [];
  late StudyTopic current;
  bool busy = false, failed = false;
  late SharedPreferences prefs;
  final missed = <String>{};
  List<Exercise> quiz = [];
  int index = 0, score = 0;
  String? picked;
  bool get active => mounted && owner == c.tutorKey && !c.mockActive;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final topics = await StudyTopic.load(c, lang);
      prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      missed.addAll(prefs.getStringList('$owner.missed') ?? []);
      final saved = prefs.getString(owner);
      if (saved != null) {
        for (final entry in jsonDecode(saved) as List) {
          log.add(Map<String, String>.from(entry));
        }
      }
      current = topics.firstWhere(
        (t) => t.id == widget.topic,
        orElse: () => topics.firstWhere(
          (t) => t.subject == c.activeSubject,
          orElse: () => topics.first,
        ),
      );
      setState(() => bank = topics);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void bottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
  });
  void select(StudyTopic t) {
    setState(() {
      current = t;
      quiz = [];
      picked = null;
      input.clear();
    });
    bottom();
  }

  void add(String q, String a) {
    if (!active) return;
    setState(() {
      log.add({'topic': current.id, 'q': q, 'a': a});
      if (log.length > 80) log.removeAt(0);
      busy = false;
    });
    prefs.setString(owner, jsonEncode(log));
    bottom();
  }

  String get refusal => tr(
    'Мен тек Қазақстан тарихы, математикалық сауаттылық және оқу сауаттылығы бойынша көмектесемін. Қай пәнді қарастырамыз?',
    'Я помогаю только с историей Казахстана, математической грамотностью и грамотностью чтения. Какой предмет разберём?',
  );
  String get missing => tr(
    'Бұл сұраққа материал жеткіліксіз. Тақырыпты нақтылап көр.',
    'В материалах недостаточно данных. Уточни тему или выбери другой урок.',
  );
  List<String> get labels => [
    tr('Түсіндір', 'Объясни'),
    tr('Мені тексер', 'Проверь меня'),
    tr('Қатемді талда', 'Разбери ошибку'),
    tr('Мысал келтір', 'Приведи пример'),
    tr('Қысқаша конспект', 'Конспект'),
    tr('Әлсіз тұстарым', 'Слабые темы'),
  ];
  void action(int i) {
    if (!active || busy || quiz.isNotEmpty) return;
    final label = labels[i], errors = current.errors(c, missed);
    switch (i) {
      case 1:
        setState(() {
          quiz = (List<Exercise>.of(current.tasks)..shuffle()).take(3).toList();
          for (final e in quiz) {
            e.options.shuffle();
          }
          index = score = 0;
          picked = null;
        });
        bottom();
        return;
      case 2:
        add(
          label,
          errors.isEmpty
              ? tr(
                  'Бұл тақырыпта тіркелген қате жоқ.',
                  'В этой теме нет сохранённых ошибок.',
                )
              : current.explain(errors.first),
        );
        return;
      case 3:
        final e = current.tasks.last;
        add(
          label,
          current.subject == 'math'
              ? TutorTask(
                  subject: 'math',
                  id: e.id,
                  prompt: e.prompt,
                  lang: lang,
                ).reply(HelpKind.example)
              : current.explain(e),
        );
        return;
      case 4:
        add(
          label,
          current.paragraph
              ? current.summary
              : current.tasks
                    .map(
                      (e) => '• ${e.note.split(RegExp(r"(?<=[.!?]) ")).first}',
                    )
                    .toSet()
                    .join('\n\n'),
        );
        return;
      case 5:
        final weak =
            bank
                .where(
                  (t) =>
                      t.subject == current.subject &&
                      t.errors(c, missed).isNotEmpty,
                )
                .toList()
              ..sort(
                (a, b) => b
                    .errors(c, missed)
                    .length
                    .compareTo(a.errors(c, missed).length),
              );
        add(
          label,
          weak.isEmpty
              ? tr(
                  'Бұл пәнде тіркелген қате жоқ. Нақты баға үшін көбірек тапсырма орында.',
                  'Нет сохранённых ошибок по предмету. Для оценки реши ещё несколько задач.',
                )
              : [
                  tr(
                    'Қайталауға арналған тақырыптар · қате саны',
                    'Повтори эти темы · число ошибок',
                  ),
                  '',
                  for (final t in weak.take(5))
                    '${t.title} — ${t.errors(c, missed).length}',
                ].join('\n'),
        );
        return;
      default:
        ask(label, explain: true);
    }
  }

  Future<void> ask(String raw, {bool explain = false}) async {
    final text = raw.trim();
    if (!active || busy || quiz.isNotEmpty || text.isEmpty) return;
    input.clear();
    if (unrelated(text)) {
      add(text, refusal);
      return;
    }
    if (!explain) {
      final idx = labels.indexWhere(
        (s) => s.toLowerCase() == text.toLowerCase(),
      );
      if (idx >= 0) {
        action(idx);
        return;
      }
    }
    final hit = explain ? null : retrieve(bank, current, text);
    if (hit != null && hit.$1 != current) select(hit.$1);
    final local = explain
        ? (current.paragraph
              ? current.summary
              : current.explain(current.tasks.first))
        : hit?.$2;
    if (c.supabase.isSignedIn) {
      setState(() => busy = true);
      try {
        final answer = await c.supabase.askBarys(current.id, lang, text);
        if (!active) return;
        if (answer != null && answer.isNotEmpty) {
          add(text, answer);
          return;
        }
      } catch (_) {
        /* No model response: show the course excerpt explicitly. */
      }
      if (!active) return;
      add(
        text,
        tr('Онлайн жауап қолжетімсіз. ', 'Онлайн-ответ недоступен. ') +
            (local ?? missing),
      );
    } else {
      add(text, local ?? missing);
    }
  }

  void topics({bool history = false}) {
    final recent = log.reversed.map((e) => e['topic']).toSet();
    final items = history
        ? [for (final id in recent) ...bank.where((t) => t.id == id)]
        : bank.where((t) => t.subject == current.subject).toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .62,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  history
                      ? tr('Диалогтар', 'Диалоги')
                      : tr('Тақырыпты таңда', 'Выбери тему'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              if (items.isEmpty)
                Text(tr('Әзірге диалог жоқ', 'Диалогов пока нет')),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final t = items[i];
                    return ListTile(
                      title: Text(t.title),
                      subtitle: history
                          ? Text(
                              log.lastWhere((e) => e['topic'] == t.id)['q']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                      trailing: t == current
                          ? const Icon(Icons.check_circle)
                          : null,
                      onTap: () {
                        Navigator.pop(sheet);
                        select(t);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget exercise() {
    final e = quiz[index], qc = context.qc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${index + 1} / ${quiz.length}',
          style: TextStyle(color: qc.accentInk),
        ),
        if (current.subject == 'reading') Text(current.summary),
        Text(
          e.prompt,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        for (final option in e.options)
          OutlinedButton(
            onPressed: picked != null
                ? null
                : () {
                    setState(() {
                      picked = option;
                      if (option == e.correct) {
                        score++;
                        missed.remove(e.id);
                      } else {
                        missed.add(e.id);
                      }
                      prefs.setStringList('$owner.missed', missed.toList());
                    });
                    bottom();
                  },
            child: Text(
              option,
              style: TextStyle(
                color: picked != null && option == e.correct
                    ? qc.accentInk
                    : option == picked
                    ? qc.danger
                    : qc.ink,
              ),
            ),
          ),
        if (picked != null) ...[
          Text('${e.correct} · ${e.note}'),
          FilledButton(
            onPressed: () {
              if (index + 1 == quiz.length) {
                final result = '$score / ${quiz.length}';
                quiz = [];
                add(labels[1], result);
              } else {
                setState(() {
                  index++;
                  picked = null;
                });
                bottom();
              }
            },
            child: Text(
              index + 1 == quiz.length
                  ? tr('Нәтиже', 'Результат')
                  : tr('Келесі', 'Далее'),
            ),
          ),
        ],
        TextButton(
          onPressed: () => setState(() => quiz = []),
          child: Text(tr('Тесттен шығу', 'Выйти из теста')),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    if (widget.topic != null)
                      const BackButton()
                    else
                      const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Барыс AI',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (active && bank.isNotEmpty)
                      IconButton(
                        tooltip: tr('Диалогтар', 'Диалоги'),
                        onPressed: busy ? null : () => topics(history: true),
                        icon: const Icon(Icons.history_rounded),
                      ),
                  ],
                ),
                if (!active)
                  Expanded(
                    child: Center(
                      child: Text(
                        tr(
                          'ҰБТ аяқталған соң көмек ашылады',
                          'Помощь откроется после завершения ЕНТ',
                        ),
                      ),
                    ),
                  )
                else if (bank.isEmpty)
                  Expanded(
                    child: Center(
                      child: failed
                          ? Text(missing)
                          : const CircularProgressIndicator(),
                    ),
                  )
                else
                  ...content(qc),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> content(QadamColors qc) {
    final thread = log.where((e) => e['topic'] == current.id).toList();
    final shade = qc.subjectColor(current.subject);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (final s in ['history', 'math', 'reading'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: s == current.subject
                          ? shade
                          : qc.surface,
                      foregroundColor: s == current.subject
                          ? Colors.white
                          : qc.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: busy
                        ? null
                        : () => select(bank.firstWhere((t) => t.subject == s)),
                    child: FittedBox(
                      child: Text(
                        AppCopy.subjectShort(lang, s),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      ListTile(
        onTap: busy ? null : () => topics(),
        leading: Icon(Icons.menu_book_rounded, color: shade),
        title: Text(
          current.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        trailing: const Icon(Icons.expand_more),
      ),
      Expanded(
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [
            if (thread.isEmpty && quiz.isEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: qc.accentSoft,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const BarysMascot(mood: BarysMood.greeting, size: 86),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Бірге талдайық!', 'Разберём вместе?'),
                            style: TextStyle(
                              fontSize: 21,
                              height: 1.1,
                              color: qc.accentInk,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(
                              'Тақырып таңда немесе төменге сұрағыңды жаз.',
                              'Выбери тему или напиши вопрос внизу.',
                            ),
                            style: TextStyle(color: qc.ink, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            for (final m in thread) ...[
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: qc.accentSoft,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(m['q']!),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: SelectableText(
                  m['a']!,
                  style: TextStyle(color: qc.ink, fontSize: 16, height: 1.45),
                ),
              ),
            ],
            if (busy) const LinearProgressIndicator(),
            if (quiz.isNotEmpty)
              exercise()
            else if (thread.isEmpty)
              for (int i = 0; i < labels.length; i++)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 5),
                  leading: Icon(
                    [
                      Icons.lightbulb_outline,
                      Icons.quiz_outlined,
                      Icons.manage_search,
                      Icons.functions,
                      Icons.notes,
                      Icons.bar_chart,
                    ][i],
                    color: shade,
                  ),
                  title: Text(
                    labels[i],
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Icon(Icons.chevron_right, color: qc.inkMuted),
                  onTap: busy ? null : () => action(i),
                ),
          ],
        ),
      ),
      if (quiz.isEmpty) ...[
        if (thread.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (int i = 0; i < labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(labels[i]),
                      onPressed: busy ? null : () => action(i),
                    ),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          child: TextField(
            controller: input,
            enabled: !busy,
            maxLength: 400,
            onSubmitted: ask,
            textInputAction: TextInputAction.send,
            decoration: InputDecoration(
              counterText: '',
              hintText: tr('Барыстан сұра…', 'Спроси Барыса…'),
              filled: true,
              fillColor: qc.surface,
              helperText: c.supabase.isSignedIn
                  ? tr(
                      'Сұрағың AI қызметіне жіберіледі',
                      'Вопрос отправляется в сервис ИИ',
                    )
                  : tr(
                      'Офлайн · Qadam материалдары',
                      'Офлайн · материалы Qadam',
                    ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: qc.border),
              ),
              suffixIcon: IconButton(
                onPressed: busy ? null : () => ask(input.text),
                icon: Icon(
                  Icons.arrow_circle_up_rounded,
                  size: 32,
                  color: qc.accentInk,
                ),
              ),
            ),
          ),
        ),
      ],
    ];
  }
}
