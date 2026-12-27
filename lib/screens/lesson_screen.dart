import '../widgets/lesson_runner.dart';
import 'study.dart';

import '../data/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';

import '../widgets/barys_mascot.dart';
import '../widgets/lesson_results.dart';
import '../widgets/tactile_widgets.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({
    super.key,
    required this.controller,
    required this.lesson,
  });

  final QadamController controller;
  final LessonItem lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _qIndex = 0;
  int? _selected;
  bool _checked = false;

  bool _finished = false;
  int _correctCount = 0;
  int _earnedXp = 0;
  int? _newPart;
  late List<QuestionItem> _questions = widget.lesson.questions;
  final _errors = <MissedAnswer>[];
  bool _review = false;
  void _restart(bool review) {
    setState(() {
      _questions = review
          ? [for (final e in _errors) e.question]
          : widget.lesson.questions;
      _review = review;
      _errors.clear();
      _qIndex = 0;
      _selected = null;
      _checked = false;
      _finished = false;
      _earnedXp = 0;
      _correctCount = 0;
      _newPart = null;
    });
  }

  void _playCelebrationSound() {
    if (!widget.controller.soundEnabled) return;
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  void _check() {
    if (_selected == null || _checked) return;
    final q = _questions[_qIndex];
    final isCorrect = _selected == q.correctIndex;
    setState(() {
      _checked = true;
      if (isCorrect) {
        _correctCount += 1;
        _earnedXp += 10;
      } else {
        _errors.add((
          question: q,
          picked: q.options[_selected!].of(widget.controller.lang),
        ));
      }
    });
    widget.controller.recordAnswer(questionId: q.id, isCorrect: isCorrect);
  }

  void _next() {
    if (_qIndex < _questions.length - 1) {
      setState(() {
        _qIndex += 1;
        _selected = null;
        _checked = false;
      });
    } else {
      final total = _questions.length;
      final bonus = _review
          ? 0
          : _correctCount == total
          ? 15
          : 5;
      final before = widget.controller.unlockedYurtParts;
      if (!_review) {
        widget.controller.finishLesson(
          lessonId: widget.lesson.id,
          correctCount: _correctCount,
          totalQuestions: total,
        );
        final after = widget.controller.unlockedYurtParts;
        if (after > before) _newPart = after;
      }
      _playCelebrationSound();

      setState(() {
        _earnedXp += bonus;
        _finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = widget.controller;
    final lang = c.lang;

    final total = _questions.length;

    if (_finished) {
      return LessonResults(
        controller: c,
        subject: widget.lesson.subject,
        title: widget.lesson.title.of(lang),
        total: total,
        errors: List.of(_errors),
        xp: _earnedXp,
        newPart: _newPart,
        review: _review,
        retry: () => _restart(true),
        restart: () => _restart(false),
      );
    }
    if (c.hearts <= 0 && !_checked) {
      return Scaffold(
        backgroundColor: qc.canvas,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: BarysMascot(mood: BarysMood.sad, size: 120),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppCopy.tr(
                        lang,
                        kk: 'Жүректер таусылды',
                        ru: 'Жизни закончились',
                        en: 'Out of hearts',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TactileButton(
                      backgroundColor: qc.accent,
                      lipColor: qc.accentLip,
                      onPressed: () {
                        c.restoreHearts();
                        setState(() {});
                      },
                      child: Text(
                        AppCopy.tr(
                          lang,
                          kk: 'Жүректерді толтыру (5)',
                          ru: 'Восстановить (5)',
                          en: 'Refill hearts (5)',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TactileButton(
                      backgroundColor: qc.surface,
                      lipColor: qc.borderStrong,
                      borderColor: qc.border,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        AppCopy.tr(
                          lang,
                          kk: 'Жолға оралу',
                          ru: 'К пути',
                          en: 'Back to path',
                        ),
                        style: TextStyle(
                          color: qc.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final q = _questions[_qIndex];
    return LessonRunner(
      continuesPassage:
          _qIndex > 0 &&
          _questions[_qIndex - 1].context?.body.kk == q.context?.body.kk,
      key: ValueKey(q.id),
      controller: c,
      question: q,
      index: _qIndex,
      total: total,
      selected: _selected,
      checked: _checked,
      onSelect: (i) => setState(() => _selected = i),
      onCheck: _check,
      onNext: _next,
    );
  }
}

Future<void> openLesson(
  BuildContext context,
  QadamController c,
  LessonRef ref,
) async {
  // The first lesson can finish loading after onboarding has been replaced.
  final route = ModalRoute.of(context);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final LessonItem lesson;
  try {
    lesson = await ref.load();
  } catch (_) {
    if (messenger.mounted && route?.isCurrent == true) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            AppCopy.tr(
              c.lang,
              kk: 'Сабақ жүктелмеді',
              ru: 'Не удалось загрузить урок',
              en: 'Lesson unavailable',
            ),
          ),
        ),
      );
    }
    return;
  }
  if (!navigator.mounted || route?.isCurrent != true) return;
  await navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => Study(
        lesson: lesson,
        c: c,
        media: ref.media,
        quiz: LessonScreen(controller: c, lesson: lesson),
      ),
    ),
  );
}
