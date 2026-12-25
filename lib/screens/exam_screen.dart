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
      _Mode.mock => bundle.mock(c.seen),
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
    _durationSeconds = mode == _Mode.mock ? 2700 : questions.length * 75;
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

    for (final q in questions) {
      final picked = _answers[q.id];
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
                  _MockBanner(controller: c, onStart: _startExam),
                  const SizedBox(height: 8),
                  _PracticeRow(
                    title: tr(
                      '5-сынып · Қазақстан тарихы',
                      '5 класс · История Казахстана',
                      'Grade 5 · History (RU)',
                    ),
                    icon: Icons.menu_book_rounded,
                    color: qc.history,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            FlatControls(child: History5Screen(controller: c)),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: qc.border),
                  const SizedBox(height: 24),
                  Text(
                    tr('Жаттығу', 'Тренировка', 'Practice'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TactileButton(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    backgroundColor: qc.surfaceSoft,
                    lipColor: qc.borderStrong,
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
                  const SizedBox(height: 8),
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
                      ),
                  ]) ...[
                    _PracticeRow(
                      title: item.$2,
                      count: item.$3,
                      icon: item.$4,
                      color: item.$5,
                      onTap: () => _startExam(item.$1),
                    ),
                    Divider(height: 1, indent: 44, color: qc.border),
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
      final wrongQuestions = questions
          .where((q) => res.wrongIds.contains(q.id))
          .toList();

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
                  _ScorePanel(
                    result: res,
                    lang: lang,
                    skipped: questions.length - _answers.length,
                  ),
                  const SizedBox(height: 20),
                  if (res.totalQuestions == 40) ...[
                    for (final subject in c.content!.subjects)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _BlockRow(
                          color: qc.subjectColor(subject.id),
                          label: AppCopy.subjectFull(lang, subject.id),
                          value:
                              '${switch (subject.id) {
                                'history' => res.historyCorrect,
                                'math' => res.mathCorrect,
                                _ => res.readingCorrect,
                              }} / ${subject.entPoints}',
                        ),
                      ),
                    const SizedBox(height: 6),
                  ],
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
                  if (wrongQuestions.isNotEmpty)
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
                            '${wrongQuestions.length}',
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
                    for (final q in wrongQuestions) ...[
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
                              mistake: true,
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

    // Active running 40-question exam
    final q = questions[_index];
    final subColor = qc.subjectColor(q.subject);
    final answeredCount = _answers.length;
    final picked = _answers[q.id];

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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: qc.subjectSoft(q.subject),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    AppCopy.subjectFull(lang, q.subject),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: subColor,
                    ),
                  ),
                ),
                if (q.context != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: qc.surfaceSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: qc.border),
                    ),
                    child: Text(
                      q.context!.body.of(lang),
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  q.prompt.of(lang),
                  style: const TextStyle(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w700,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < q.options.length; i++) ...[
                  TactileButton(
                    height: 54,
                    backgroundColor: picked == i ? qc.mathSoft : qc.surface,
                    lipColor: picked == i ? qc.mathLip : qc.borderStrong,
                    borderColor: picked == i ? qc.math : qc.border,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    onPressed: () => setState(() => _answers[q.id] = i),
                    child: Row(
                      children: [
                        Text(
                          '${i + 1}',
                          style: monoStyle(
                            size: 12,
                            color: picked == i ? qc.math : qc.inkMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.options[i].of(lang),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),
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
          child: Row(
            children: [
              Expanded(
                child: TactileButton(
                  height: 46,
                  backgroundColor: qc.surface,
                  lipColor: qc.borderStrong,
                  borderColor: qc.border,
                  onPressed: _index > 0
                      ? () => setState(() => _index -= 1)
                      : null,
                  child: Text(
                    AppCopy.tr(lang, kk: 'Артқа', ru: 'Назад', en: 'Prev'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _index < questions.length - 1
                    ? TactileButton(
                        height: 46,
                        backgroundColor: qc.accent,
                        lipColor: qc.accentLip,
                        onPressed: () => setState(() => _index += 1),
                        child: Text(
                          AppCopy.tr(
                            lang,
                            kk: 'Келесі',
                            ru: 'Дальше',
                            en: 'Next',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : TactileButton(
                        height: 46,
                        backgroundColor: qc.accent,
                        lipColor: qc.accentLip,
                        onPressed: _confirmSubmit,
                        child: Text(
                          AppCopy.tr(
                            lang,
                            kk: 'Аяқтау',
                            ru: 'Завершить',
                            en: 'Finish',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ],
          ),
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
          if (result.totalQuestions == 40) ...[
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
  const _MockBanner({required this.controller, required this.onStart});
  final QadamController controller;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final lang = controller.lang;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final subjects = controller.content!.subjects;
    final total = subjects.fold<int>(0, (sum, s) => sum + s.entPoints);
    final qc = context.qc;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: qc.mathSoft,
        borderRadius: BorderRadius.circular(24),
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
                      style: TextStyle(
                        fontSize: 24,
                        letterSpacing: -.65,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: qc.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 18, color: qc.math),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tr(
                              '$total сұрақ  ·  45 мин',
                              '$total вопросов  ·  45 мин',
                              '$total questions  ·  45 min',
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              color: qc.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const BarysMascot(mood: BarysMood.greeting, size: 88),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final subject in subjects) ...[
                if (subject != subjects.first)
                  SizedBox(
                    height: 34,
                    child: VerticalDivider(
                      width: 1,
                      color: qc.math.withValues(alpha: .26),
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${subject.entPoints}',
                        style: monoStyle(size: 18, color: qc.math),
                      ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppCopy.subjectShort(lang, subject.id),
                            style: TextStyle(
                              fontSize: 13,
                              color: qc.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          TactileButton(
            backgroundColor: qc.ink,
            lipColor: qc.ink,
            height: 48,
            onPressed: onStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow_rounded, color: qc.canvas),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    tr('Тестті бастау', 'Начать тест', 'Start test'),
                    style: TextStyle(
                      color: qc.canvas,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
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
    required this.onTap,
    this.count,
  });
  final String title;
  final IconData icon;
  final Color color;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return TactileButton(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      backgroundColor: qc.canvas,
      lipColor: qc.borderStrong,
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (count != null)
            Text('$count', style: monoStyle(size: 14, color: qc.inkMuted)),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, color: qc.inkSubtle, size: 22),
        ],
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel({
    required this.result,
    required this.lang,
    required this.skipped,
  });
  final ExamResult result;
  final String lang;
  final int skipped;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final total = result.totalQuestions;
    final score = result.totalCorrect;
    final time = Duration(seconds: result.secondsSpent);
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: QadamColors.light.math,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Тест нәтижесі', 'Результат теста', 'Test result'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          child: Text(
                            '$score / $total',
                            style: monoStyle(size: 35, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 17,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, "0")}',
                              style: monoStyle(size: 13, color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  BarysMascot(
                    size: 108,
                    mood: score == total
                        ? BarysMood.celebrating
                        : BarysMood.greeting,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0, end: score / total),
                builder: (_, value, child) => LinearProgressIndicator(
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
        const SizedBox(height: 18),
        Row(
          children: [
            for (final item in [
              (
                tr('Дұрыс', 'Верно', 'Correct'),
                score,
                qc.accentInk,
                qc.accentSoft,
                Icons.check_circle_rounded,
              ),
              (
                tr('Қате', 'Ошибки', 'Wrong'),
                total - score - skipped,
                qc.danger,
                qc.dangerSoft,
                Icons.cancel_rounded,
              ),
              (
                tr('Жауапсыз', 'Без ответа', 'Skipped'),
                skipped,
                qc.inkMuted,
                qc.surfaceSoft,
                Icons.remove_circle_rounded,
              ),
            ]) ...[
              if (item.$5 != Icons.check_circle_rounded)
                const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 5,
                  ),
                  decoration: BoxDecoration(
                    color: item.$4,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.$5, color: item.$3, size: 18),
                          const SizedBox(width: 5),
                          Text(
                            '${item.$2}',
                            style: monoStyle(size: 19, color: item.$3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        child: Text(
                          item.$1,
                          style: TextStyle(
                            color: item.$3,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
