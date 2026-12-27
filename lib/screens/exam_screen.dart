import '../widgets/score_hero.dart';
import '../widgets/question_card.dart';
import '../widgets/option_button.dart';
import '../widgets/barys_mascot.dart';
import 'history5_screen.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';
import '../widgets/tactile_widgets.dart';

/// Full 40-question mandatory ENT Mock Exam (20 History + 10 Math + 10 Reading)
/// with countdown timer, question navigator, subject breakdown, and error review.
class ExamScreen extends StatelessWidget {
  const ExamScreen({super.key, required this.controller});
  final QadamController controller;

  @override
  Widget build(BuildContext context) =>
      FlatControls(child: _ExamBody(controller: controller));
}

class _ExamBody extends StatefulWidget {
  const _ExamBody({required this.controller});
  final QadamController controller;

  @override
  State<_ExamBody> createState() => _ExamScreenState();
}

enum _Mode { mock, quick, topic, section, mistakes }

class _ExamScreenState extends State<_ExamBody> {
  final selectedSubjects = {'history', 'math', 'reading'};
  int _durationSeconds = 45 * 60;
  List<QuestionItem> questions = [];
  bool _loading = false;
  _Mode _mode = _Mode.mock;

  bool _running = false;
  bool _showReview = false;
  int _index = 0;
  int _remainingSeconds = 45 * 60;
  final Map<String, int> _answers = {};
  Timer? _timer;
  DialogRoute<bool>? _confirmation;
  ExamResult? _currentResult;
  QadamController? _mockOwner;

  void _releaseMock() {
    final owner = _mockOwner;
    _mockOwner = null;
    owner?.setMockExamActive(false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _releaseMock();
    super.dispose();
  }

  Future<void> _startExam([_Mode mode = _Mode.mock]) async {
    final c = widget.controller;
    if (_loading || _running || c.mockExamActive) return;
    final bundle = c.content!;
    final ids = switch (mode) {
      _Mode.mock => bundle.mock(c.seen, selectedSubjects),
      _Mode.quick => bundle.sample(bundle.byQuestion.keys, 5, c.seen),
      _Mode.topic => bundle.sample(
        bundle.subjectIds(c.activeSubject),
        10,
        c.seen,
      ),
      _Mode.section => bundle.sample(c.section.ids, 20, c.seen),
      _Mode.mistakes => bundle.sample(
        c.mistakes.where(bundle.byQuestion.containsKey),
        20,
        {},
      ),
    };
    if (ids.isEmpty) {
      setState(() => _currentResult = null);
      return;
    }
    setState(() => _loading = true);
    // Close access before the first await, including while navigating tabs.
    if (mode == _Mode.mock) {
      _mockOwner = c;
      c.setMockExamActive(true);
    }
    try {
      questions = await bundle.questions(ids);
    } catch (_) {
      _releaseMock();
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            elevation: 0,
            content: Text(
              AppCopy.tr(
                c.lang,
                kk: 'Сұрақтар жүктелмеді',
                ru: 'Не удалось загрузить вопросы',
                en: 'Could not load questions',
              ),
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    _loading = false;
    _mode = mode;
    _durationSeconds = mode == _Mode.mock
        ? (questions.length * 45 / 40).ceil() * 60
        : questions.length * 75;
    _timer?.cancel();
    setState(() {
      _running = true;
      _showReview = false;
      _currentResult = null;
      _index = 0;
      _answers.clear();
      _remainingSeconds = _durationSeconds;
    });
    final deadline = DateTime.now().add(Duration(seconds: _durationSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final left = (deadline.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil();
      if (left <= 0) {
        final route = _confirmation;
        if (route != null && route.isActive) {
          route.navigator?.removeRoute(route);
        }
        _remainingSeconds = 0;
        _submitExam();
      } else {
        setState(() => _remainingSeconds = left.clamp(0, _durationSeconds));
      }
    });
  }

  Future<void> _confirmSubmit() async {
    final c = widget.controller;
    final count = questions.length - _answers.length;
    if (count == 0) return _submitExam();
    final qc = context.qc;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(c.lang, kk: kk, ru: ru, en: en);
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<bool>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      builder: (dialog) => Dialog(
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: qc.canvas,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(
                          'Тестті аяқтайсың ба?',
                          'Завершить тест?',
                          'Finish the test?',
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const BarysMascot(mood: BarysMood.greeting, size: 78),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: qc.amberSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: qc.amber,
                            size: 21,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tr(
                                'Жауапсыз сұрақтар',
                                'Без ответа',
                                'Unanswered',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '$count / ${questions.length}',
                            style: monoStyle(size: 13, color: qc.ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          'Бұл сұрақтар қате болып есептеледі.',
                          'Пропущенные вопросы засчитаются как ошибки.',
                          'Skipped questions will count as mistakes.',
                        ),
                        style: TextStyle(color: qc.inkMuted, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TactileButton(
                  backgroundColor: qc.accent,
                  lipColor: qc.accentLip,
                  onPressed: () => Navigator.pop(dialog, false),
                  child: Text(
                    tr('Жалғастыру', 'Продолжить', 'Continue'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TactileButton(
                  backgroundColor: qc.surface,
                  lipColor: qc.borderStrong,
                  borderColor: qc.border,
                  onPressed: () => Navigator.pop(dialog, true),
                  child: Text(
                    tr('Тестті аяқтау', 'Завершить тест', 'Finish test'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    _confirmation = route;
    final confirmed = await navigator.push(route);
    _confirmation = null;
    if (mounted && confirmed == true) _submitExam();
  }

  void _submitExam() {
    if (!_running) return;
    _timer?.cancel();

    var his = 0;
    var math = 0;
    var read = 0;
    final wrongIds = <String>[];
    final totals = <String, int>{}, skips = <String, int>{};

    for (final q in questions) {
      final picked = _answers[q.id];
      totals.update(q.subject, (n) => n + 1, ifAbsent: () => 1);
      if (picked == null) {
        skips.update(q.subject, (n) => n + 1, ifAbsent: () => 1);
      }
      final ok = picked == q.correctIndex;
      if (ok) {
        if (q.subject == 'history') {
          his += 1;
        } else if (q.subject == 'math') {
          math += 1;
        } else {
          read += 1;
        }
      } else {
        wrongIds.add(q.id);
      }
    }

    final result = ExamResult(
      totalCorrect: his + math + read,
      totalQuestions: questions.length,
      historyCorrect: his,
      mathCorrect: math,
      readingCorrect: read,
      secondsSpent: _durationSeconds - _remainingSeconds,
      dateIso: DateTime.now().toIso8601String(),
      wrongIds: wrongIds,
      subjectTotals: totals,
      subjectSkipped: skips,
    );

    setState(() {
      _running = false;
      _currentResult = result;
      _showReview = false;
    });
    try {
      widget.controller.finishExam(
        result,
        answered: _answers.keys,
        mock: _mode == _Mode.mock,
      );
    } finally {
      _releaseMock();
    }
  }

  String _fmtTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = widget.controller;
    final lang = c.lang;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (!_running && _currentResult == null) {
      return Column(
        children: [
          QadamTopBar(
            lang: c.lang,
            streak: c.streak,
            xp: c.xp,
            hearts: c.hearts,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MockBanner(
                    controller: c,
                    onStart: _startExam,
                    selected: selectedSubjects,
                    toggle: (id) => setState(() {
                      if (!selectedSubjects.contains(id)) {
                        selectedSubjects.add(id);
                      } else if (selectedSubjects.length > 1) {
                        selectedSubjects.remove(id);
                      }
                    }),
                  ),
                  const SizedBox(height: 18),
                  _PracticeRow(
                    title: tr(
                      'Қазақстан тарихы тақырыптары',
                      'Темы по истории Казахстана',
                      'Kazakhstan history topics',
                    ),
                    icon: Icons.menu_book_rounded,
                    color: qc.history,
                    soft: qc.historySoft,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            FlatControls(child: History5Screen(controller: c)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    tr('Жаттығу', 'Тренировка', 'Practice'),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TactileButton(
                    height: 78,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    backgroundColor: qc.surface,
                    lipColor: qc.borderStrong,
                    borderColor: qc.border,
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      elevation: 0,
                      showDragHandle: true,
                      isScrollControlled: true,
                      constraints: BoxConstraints(
                        maxWidth: 460,
                        maxHeight: MediaQuery.sizeOf(context).height * .88,
                      ),
                      useSafeArea: true,
                      backgroundColor: qc.canvas,
                      builder: (sheet) => ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
                        children: [
                          Text(
                            tr(
                              'Бөлімді таңдаңыз',
                              'Выберите раздел',
                              'Choose a section',
                            ),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final section in c.content!.sections)
                            Builder(
                              builder: (_) {
                                final active = section == c.section;
                                final color = qc.subjectColor(section.subject);
                                return Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Semantics(
                                    selected: active,
                                    child: TactileButton(
                                      height: 80,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      backgroundColor: active
                                          ? qc.subjectSoft(section.subject)
                                          : qc.surface,
                                      borderColor: active ? color : qc.border,
                                      lipColor: active
                                          ? qc.subjectLip(section.subject)
                                          : qc.borderStrong,
                                      onPressed: () {
                                        c.selectSection(section);
                                        Navigator.pop(sheet);
                                      },
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(9),
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? color
                                                  : qc.subjectSoft(
                                                      section.subject,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              switch (section.subject) {
                                                'history' =>
                                                  Icons.account_balance_rounded,
                                                'math' =>
                                                  Icons.calculate_rounded,
                                                _ => Icons.menu_book_rounded,
                                              },
                                              color: active
                                                  ? Colors.white
                                                  : color,
                                              size: 21,
                                            ),
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  AppCopy.subjectShort(
                                                    lang,
                                                    section.subject,
                                                  ),
                                                  style: TextStyle(
                                                    color: color,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  section.title.of(lang),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 15,
                                                    height: 1.15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            active
                                                ? Icons.check_circle_rounded
                                                : Icons.circle_outlined,
                                            color: active
                                                ? color
                                                : qc.borderStrong,
                                            size: 21,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${tr("Бөлім", "Раздел", "Section")} · ${AppCopy.subjectShort(lang, c.activeSubject)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: qc.subjectColor(c.activeSubject),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                c.section.title.of(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.unfold_more_rounded, color: qc.inkMuted),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final item in [
                    (
                      _Mode.quick,
                      tr(
                        'Жылдам жаттығу',
                        'Быстрая тренировка',
                        'Quick practice',
                      ),
                      5,
                      Icons.bolt_rounded,
                      qc.amber,
                      qc.amberSoft,
                    ),
                    (
                      _Mode.topic,
                      AppCopy.subjectFull(lang, c.activeSubject),
                      c.content!
                          .subjectIds(c.activeSubject)
                          .length
                          .clamp(0, 10),
                      Icons.school_rounded,
                      qc.math,
                      qc.mathSoft,
                    ),
                    (
                      _Mode.section,
                      tr(
                        'Бөлім бойынша тест',
                        'Тест по разделу',
                        'Section test',
                      ),
                      c.section.ids.length.clamp(0, 20),
                      Icons.fact_check_rounded,
                      qc.reading,
                      qc.readingSoft,
                    ),
                    if (c.mistakes.isNotEmpty)
                      (
                        _Mode.mistakes,
                        tr(
                          'Қателерді қайталау',
                          'Работа над ошибками',
                          'Retry mistakes',
                        ),
                        c.mistakes.length.clamp(0, 20),
                        Icons.replay_rounded,
                        qc.danger,
                        qc.dangerSoft,
                      ),
                  ]) ...[
                    _PracticeRow(
                      title: item.$2,
                      count: item.$3,
                      icon: item.$4,
                      color: item.$5,
                      soft: item.$6,
                      onTap: () => _startExam(item.$1),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (c.lastExamResult != null) ...[
                    const SizedBox(height: 14),
                    _ResultSummaryCard(
                      result: c.lastExamResult!,
                      lang: lang,
                      title: AppCopy.tr(
                        lang,
                        kk: 'Соңғы нәтиже',
                        ru: 'Последняя попытка',
                        en: 'Latest attempt',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (!_running && _currentResult != null) {
      final res = _currentResult!;
      final wrongIds = res.wrongIds.toSet();
      final reviewQuestions = [
        ...questions.where((q) => wrongIds.contains(q.id)),
        ...questions.where((q) => !wrongIds.contains(q.id)),
      ];

      return Column(
        children: [
          QadamTopBar(
            lang: c.lang,
            streak: c.streak,
            xp: c.xp,
            hearts: c.hearts,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr(
                            'Тест нәтижесі',
                            'Результат теста',
                            'Quiz results',
                          ),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      CloseButton(
                        onPressed: () => setState(() => _currentResult = null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ScoreHero(
                    lang: lang,
                    label: _mode == _Mode.mock
                        ? tr('ҰБТ сынағы', 'Пробный ЕНТ', 'UNT practice exam')
                        : tr('Жаттығу', 'Тренировка', 'Practice'),
                    title:
                        "${tr('Уақыт', 'Время', 'Time')} · ${_fmtTimer(res.secondsSpent)}",
                    correct: res.totalCorrect,
                    total: res.totalQuestions,
                    color: QadamColors.light.math,
                    deep: QadamColors.light.mathLip,
                  ),
                  const SizedBox(height: 12),
                  _ExamStats(lang: lang, result: res),
                  const SizedBox(height: 20),
                  Text(
                    tr('Пәндер бойынша', 'По предметам', 'By subject'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
                  ),
                  for (final subject in c.content!.subjects.where(
                    (s) => res.subjectTotals.containsKey(s.id),
                  ))
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _ExamStats(
                        lang: lang,
                        result: res,
                        subject: subject.id,
                      ),
                    ),
                  const SizedBox(height: 18),
                  TactileButton(
                    backgroundColor: qc.accent,
                    lipColor: qc.accentLip,
                    onPressed: () => _startExam(_mode),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.replay_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tr('Қайта тапсыру', 'Пройти заново', 'Retake test'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (reviewQuestions.isNotEmpty)
                    TactileButton(
                      backgroundColor: qc.surface,
                      lipColor: qc.borderStrong,
                      borderColor: qc.border,
                      onPressed: () =>
                          setState(() => _showReview = !_showReview),
                      child: Row(
                        children: [
                          Icon(Icons.fact_check_rounded, color: qc.math),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tr(
                                'Жауаптарды талдау',
                                'Разбор ответов',
                                'Review answers',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${reviewQuestions.length}',
                            style: monoStyle(size: 13, color: qc.inkMuted),
                          ),
                          Icon(
                            _showReview ? Icons.expand_less : Icons.expand_more,
                          ),
                        ],
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () => setState(() => _currentResult = null),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: Text(
                      tr('Тесттерге оралу', 'К выбору теста', 'All tests'),
                    ),
                  ),
                  if (_showReview) ...[
                    const SizedBox(height: 14),
                    for (final q in reviewQuestions) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: qc.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: qc.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppCopy.subjectShort(lang, q.subject),
                              style: monoStyle(
                                size: 11,
                                color: qc.subjectColor(q.subject),
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (q.context != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  q.context!.body.of(lang),
                                  style: TextStyle(color: qc.inkMuted),
                                ),
                              ),
                            Text(
                              q.prompt.of(lang),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (wrongIds.contains(q.id)) ...[
                              Text(
                                _answers.containsKey(q.id)
                                    ? '${tr("Сенің жауабың", "Ваш ответ", "Your answer")}: ${q.options[_answers[q.id]!].of(lang)}'
                                    : tr(
                                        'Жауап берілмеді',
                                        'Без ответа',
                                        'Unanswered',
                                      ),
                                style: TextStyle(
                                  color: qc.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            Text(
                              '${AppCopy.tr(lang, kk: 'Дұрыс:', ru: 'Верно:', en: 'Correct:')} ${q.options[q.correctIndex].of(lang)}',
                              style: TextStyle(
                                color: qc.accentInk,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              q.explanation.of(lang),
                              style: TextStyle(
                                color: qc.inkMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AskBarysButton(
                              controller: c,
                              subject: q.subject,
                              contextId: q.id,
                              mistake: wrongIds.contains(q.id),
                              picked: _answers.containsKey(q.id)
                                  ? q.options[_answers[q.id]!].of(
                                      lang == 'kk' ? 'kk' : 'ru',
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Active mock exam or practice.
    final q = questions[_index];
    final answeredCount = _answers.length;
    final picked = _answers[q.id];

    final mock = _mode == _Mode.mock;
    final controlHeight = mock ? 46.0 : 50.0;
    final controlPadding = EdgeInsets.symmetric(horizontal: mock ? 18 : 4);
    final last = _index == questions.length - 1;
    final controls = Row(
      children: [
        Expanded(
          child: TactileButton(
            height: controlHeight,
            padding: controlPadding,
            backgroundColor: qc.surface,
            lipColor: qc.borderStrong,
            borderColor: qc.border,
            onPressed: _index > 0 ? () => setState(() => _index -= 1) : null,
            child: Text(AppCopy.tr(lang, kk: 'Артқа', ru: 'Назад', en: 'Prev')),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TactileButton(
            height: controlHeight,
            padding: controlPadding,
            backgroundColor: qc.accent,
            lipColor: qc.accentLip,
            onPressed: last
                ? _confirmSubmit
                : () => setState(() => _index += 1),
            child: Text(
              last
                  ? tr('Аяқтау', 'Завершить', 'Finish')
                  : tr('Келесі', 'Дальше', 'Next'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );

    return Column(
      children: [
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: qc.canvas,
            border: Border(bottom: BorderSide(color: qc.border)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.timer_outlined,
                size: 18,
                color: _remainingSeconds < 300 ? qc.danger : qc.ink,
              ),
              const SizedBox(width: 6),
              Text(
                _fmtTimer(_remainingSeconds),
                style: monoStyle(
                  size: 14,
                  color: _remainingSeconds < 300 ? qc.danger : qc.ink,
                ),
              ),
              const Spacer(),
              Text(
                '${_index + 1}/${questions.length} · $answeredCount',
                style: monoStyle(size: 12, color: qc.inkMuted),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _confirmSubmit,
                child: Text(
                  AppCopy.tr(lang, kk: 'Аяқтау', ru: 'Сдать', en: 'Submit'),
                  style: TextStyle(
                    color: qc.accentInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Compact 1..40 jump strip
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: questions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final item = questions[i];
              final isAnswered = _answers.containsKey(item.id);
              final isCurrent = i == _index;
              return GestureDetector(
                onTap: () => setState(() => _index = i),
                child: Container(
                  width: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? qc.subjectColor(item.subject)
                        : isAnswered
                        ? qc.accentSoft
                        : qc.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: isCurrent
                          ? qc.subjectColor(item.subject)
                          : isAnswered
                          ? qc.accent
                          : qc.border,
                    ),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: monoStyle(
                      size: 11,
                      color: isCurrent
                          ? Colors.white
                          : isAnswered
                          ? qc.accentInk
                          : qc.inkMuted,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(q.id),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (q.context != null && q.subject == 'reading')
                  ReadingPassage(
                    key: ValueKey('passage-${q.id}'),
                    title: q.context!.title.of(lang),
                    body: q.context!.body.of(lang),
                    open:
                        _index == 0 ||
                        questions[_index - 1].context?.body.of(lang) !=
                            q.context!.body.of(lang),
                  )
                else if (q.context != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: qc.surfaceSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: qc.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (q.subject == 'history') ...[
                          Text(
                            tr(
                                  'Оқу үлгісі · ',
                                  'Учебная модель · ',
                                  'Study model · ',
                                ) +
                                q.context!.title.of(lang),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: qc.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Text(
                          q.context!.body.of(lang),
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
                if (q.context != null) const SizedBox(height: 14),
                QuestionCard(
                  subject: q.subject,
                  title: AppCopy.subjectFull(lang, q.subject),
                  prompt: q.prompt.of(lang),
                ),
                if (_mode != _Mode.mock) ...[
                  const SizedBox(height: 10),
                  AskBarysButton(
                    controller: c,
                    subject: q.subject,
                    contextId: q.id,
                    inQuiz: true,
                    hintQuestion: q,
                  ),
                ],
                const SizedBox(height: 16),
                for (var i = 0; i < q.options.length; i++) ...[
                  OptionButton(
                    index: i,
                    label: q.options[i].of(lang),
                    selected: picked == i,
                    isCorrectAnswer: false,
                    isWrongPicked: false,
                    onTap: () => setState(() => _answers[q.id] = i),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: qc.canvas,
            border: Border(top: BorderSide(color: qc.border)),
          ),
          child: controls,
        ),
      ],
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({
    required this.color,
    required this.label,
    required this.value,
  });
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
        ),
        Text(value, style: monoStyle(size: 14, color: color)),
      ],
    );
  }
}

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({
    required this.result,
    required this.lang,
    required this.title,
  });

  final ExamResult result;
  final String lang;
  final String title;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final mins = result.secondsSpent ~/ 60;
    final secs = (result.secondsSpent % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: qc.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: qc.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$mins:$secs',
                style: monoStyle(size: 12, color: qc.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${result.totalCorrect} / ${result.totalQuestions}',
            style: monoStyle(size: 30, color: qc.accentInk),
          ),
          const SizedBox(height: 12),
          if (result.subjectTotals.isNotEmpty) ...[
            for (final id in result.subjectTotals.keys)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _ExamStats(lang: lang, result: result, subject: id),
              ),
          ] else if (result.totalQuestions == 40) ...[
            _BlockRow(
              color: qc.history,
              label: AppCopy.subjectShort(lang, 'history'),
              value: '${result.historyCorrect}/20',
            ),
            const SizedBox(height: 6),
            _BlockRow(
              color: qc.math,
              label: AppCopy.subjectShort(lang, 'math'),
              value: '${result.mathCorrect}/10',
            ),
            const SizedBox(height: 6),
            _BlockRow(
              color: qc.reading,
              label: AppCopy.subjectShort(lang, 'reading'),
              value: '${result.readingCorrect}/10',
            ),
          ],
        ],
      ),
    );
  }
}

class _MockBanner extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> toggle;
  const _MockBanner({
    required this.selected,
    required this.toggle,
    required this.controller,
    required this.onStart,
  });
  final QadamController controller;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final lang = controller.lang;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final subjects = controller.content!.subjects;
    int quota(String id, int maximum) =>
        controller.content!.subjectIds(id).length.clamp(0, maximum);
    final total = subjects
        .where((s) => selected.contains(s.id))
        .fold<int>(0, (sum, s) => sum + quota(s.id, s.entPoints));
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff132948), Color(0xff315ac7)],
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        'ҰБТ сынама тесті',
                        'Пробный тест ЕНТ',
                        'ENT mock exam',
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr(
                        '$total сұрақ  ·  ${(total * 45 / 40).ceil()} мин',
                        '$total вопросов  ·  ${(total * 45 / 40).ceil()} мин',
                        '$total questions  ·  ${(total * 45 / 40).ceil()} min',
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const BarysMascot(mood: BarysMood.greeting, size: 88),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              '1–3 пәнді таңдаңыз. Барыс AI тесттен кейін ашылады.\nQadam жаттығуы. ҰТО-ның ресми тесті емес.',
              'Выберите от 1 до 3 предметов. Барыс AI доступен после теста.\nТренировка Qadam. Неофициальный тест.',
              'Choose 1–3 subjects. Barys AI is available after the test.\nIndependent Qadam practice, not an official exam.',
            ),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          for (final s in subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => toggle(s.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: selected.contains(s.id)
                        ? Colors.white24
                        : Colors.black12,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected.contains(s.id)
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: selected.contains(s.id)
                            ? const Color(0xff89f4da)
                            : Colors.white60,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppCopy.subjectShort(lang, s.id),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        quota(s.id, s.entPoints).toString(),
                        style: monoStyle(size: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          TactileButton(
            backgroundColor: Colors.white,
            lipColor: QadamColors.light.mathLip,
            onPressed: onStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_arrow_rounded,
                  color: QadamColors.light.mathLip,
                ),
                const SizedBox(width: 6),
                Text(
                  tr('Тестті бастау', 'Начать тест', 'Start test'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: QadamColors.light.mathLip,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeRow extends StatelessWidget {
  const _PracticeRow({
    required this.title,
    required this.icon,
    required this.color,
    required this.soft,
    required this.onTap,
    this.count,
  });
  final String title;
  final IconData icon;
  final Color color, soft;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return TactileButton(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: qc.surface,
      lipColor: qc.borderStrong,
      borderColor: qc.border,
      onPressed: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                height: 1.18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (count != null)
            Text('$count', style: monoStyle(size: 14, color: qc.inkMuted)),
          Icon(Icons.chevron_right_rounded, color: qc.inkSubtle, size: 20),
        ],
      ),
    );
  }
}

class _ExamStats extends StatelessWidget {
  const _ExamStats({required this.lang, required this.result, this.subject});
  final String lang;
  final ExamResult result;
  final String? subject;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc, id = subject;
    final total = id == null
        ? result.totalQuestions
        : result.subjectTotals[id]!;
    final correct = id == null ? result.totalCorrect : result.correctFor(id);
    final skipped = id == null
        ? result.skipped
        : result.subjectSkipped[id] ?? 0;
    final wrong = id == null
        ? total - correct - skipped
        : result.incorrectFor(id);
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final stats = [
      (
        tr('Дұрыс', 'Верно', 'Correct'),
        correct,
        qc.accent,
        Icons.check_circle_rounded,
      ),
      (tr('Қате', 'Ошибки', 'Wrong'), wrong, qc.danger, Icons.cancel_rounded),
      (
        tr('Жауапсыз', 'Без ответа', 'Skipped'),
        skipped,
        qc.inkMuted,
        Icons.remove_circle_rounded,
      ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: qc.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: qc.border),
      ),
      child: Column(
        children: [
          if (id != null) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: qc.subjectSoft(id),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    switch (id) {
                      'history' => Icons.account_balance_rounded,
                      'math' => Icons.calculate_rounded,
                      _ => Icons.menu_book_rounded,
                    },
                    color: qc.subjectColor(id),
                    size: 19,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    AppCopy.subjectFull(lang, id),
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.22,
                      fontWeight: FontWeight.w700,
                      color: qc.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$correct / $total',
                  style: monoStyle(size: 14, color: qc.subjectColor(id)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  for (final item in stats)
                    if (item.$2 > 0)
                      Expanded(
                        flex: item.$2,
                        child: Container(
                          height: 7,
                          color: item.$4 == Icons.remove_circle_rounded
                              ? qc.borderStrong
                              : item.$3,
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              for (final (i, item) in stats.indexed) ...[
                if (i > 0)
                  SizedBox(
                    height: 32,
                    child: VerticalDivider(width: 1, color: qc.border),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.$4, size: 17, color: item.$3),
                          const SizedBox(width: 4),
                          Text(
                            item.$2.toString(),
                            style: TextStyle(
                              fontSize: id == null ? 21 : 17,
                              fontWeight: FontWeight.w700,
                              color: qc.ink,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        item.$1,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: qc.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
