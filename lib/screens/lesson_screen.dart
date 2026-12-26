import '../widgets/motion.dart';
import '../widgets/option_button.dart';
import '../data/repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/hearth_fire.dart';
import '../widgets/tactile_widgets.dart';
import '../widgets/tutor_button.dart';
import '../widgets/yurt_widget.dart';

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

class _LessonScreenState extends State<LessonScreen>
    with SingleTickerProviderStateMixin {
  int _qIndex = 0;
  int? _selected;
  bool _checked = false;
  bool _termOpen = false;
  bool _finished = false;
  int _correctCount = 0;
  int _earnedXp = 0;
  int _prevYurtParts = 0;
  int _newYurtParts = 0;
  late final AnimationController _yurtAnim;

  @override
  void initState() {
    super.initState();
    _yurtAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );
  }

  @override
  void dispose() {
    _yurtAnim.dispose();
    super.dispose();
  }

  String _yurtPartName(String lang, int part) => switch (part) {
    1 => AppCopy.tr(lang, kk: 'Кереге', ru: 'Кереге', en: 'Kerege'),
    2 => AppCopy.tr(lang, kk: 'Уықтар', ru: 'Уыки', en: 'Uyki'),
    3 => AppCopy.tr(lang, kk: 'Киіз', ru: 'Киіз', en: 'Kiiz'),
    _ => AppCopy.tr(lang, kk: 'Шаңырақ', ru: 'Шаңырақ', en: 'Shanyrak'),
  };

  void _playCelebrationSound() {
    if (!widget.controller.soundEnabled) return;
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
  }

  void _check() {
    if (_selected == null || _checked) return;
    final q = widget.lesson.questions[_qIndex];
    final isCorrect = _selected == q.correctIndex;
    setState(() {
      _checked = true;
      if (isCorrect) {
        _correctCount += 1;
        _earnedXp += 10;
      }
    });
    widget.controller.recordAnswer(questionId: q.id, isCorrect: isCorrect);
  }

  void _next() {
    if (_qIndex < widget.lesson.questions.length - 1) {
      setState(() {
        _qIndex += 1;
        _selected = null;
        _checked = false;
        _termOpen = false;
      });
    } else {
      final total = widget.lesson.questions.length;
      final bonus = _correctCount == total ? 15 : 5;
      _prevYurtParts = widget.controller.unlockedYurtParts;
      widget.controller.finishLesson(
        lessonId: widget.lesson.id,
        correctCount: _correctCount,
        totalQuestions: total,
      );
      _newYurtParts = widget.controller.unlockedYurtParts;
      _playCelebrationSound();
      _yurtAnim.forward(from: 0);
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
    final subColor = qc.subjectColor(widget.lesson.subject);
    final subSoft = qc.subjectSoft(widget.lesson.subject);
    final total = widget.lesson.questions.length;

    if (_finished) {
      final unlockedNewPart = _newYurtParts > _prevYurtParts ? _newYurtParts : null;
      final disableAnim = MediaQuery.disableAnimationsOf(context);

      // Staggered celebration sequence:
      // 1) Yurt part drops into place (0.00 -> 0.42)
      // 2) Barys jumps happily (0.22 -> 0.65)
      // 3) Headline & unlock pill reveal (0.45 -> 0.70)
      // 4) Hearth fire card -> XP card -> score card -> Continue button (0.60 -> 1.00)
      double segment(double start, double end) {
        if (disableAnim) return 1.0;
        final t = ((_yurtAnim.value - start) / (end - start)).clamp(0.0, 1.0);
        return t;
      }

      return Scaffold(
        backgroundColor: qc.canvas,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AnimatedBuilder(
                animation: _yurtAnim,
                builder: (_, _) {
                  final yurtProg = Curves.easeOutBack.transform(segment(0.0, 0.42)).clamp(0.0, 1.0);
                  final barysT = segment(0.20, 0.62);
                  final barysScale = disableAnim ? 1.0 : (0.75 + 0.25 * Curves.elasticOut.transform(barysT));
                  final barysJumpY = disableAnim ? 0.0 : -18.0 * (1 - (barysT * 2 - 1).abs()).clamp(0.0, 1.0);
                  final textT = Curves.easeOut.transform(segment(0.45, 0.70));
                  final fireT = Curves.easeOutBack.transform(segment(0.58, 0.80)).clamp(0.0, 1.0);
                  final xpT = Curves.easeOutBack.transform(segment(0.68, 0.88)).clamp(0.0, 1.0);
                  final scoreT = Curves.easeOutBack.transform(segment(0.76, 0.94)).clamp(0.0, 1.0);
                  final btnT = Curves.easeOut.transform(segment(0.82, 1.0));

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text('QADAM', style: monoStyle(size: 12, color: qc.inkMuted)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: 1.0,
                                  minHeight: 12,
                                  backgroundColor: qc.surfaceSoft,
                                  valueColor: AlwaysStoppedAnimation(qc.accent),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.check_circle_rounded, color: qc.accent, size: 22),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Transform.translate(
                              offset: Offset(0, barysJumpY),
                              child: Transform.scale(
                                scale: barysScale,
                                child: Opacity(
                                  opacity: segment(0.18, 0.34),
                                  child: const BarysMascot(mood: BarysMood.celebrating, size: 128),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: YurtWidget(
                                unlockedParts: _newYurtParts == 0 ? 1 : _newYurtParts,
                                highlightedPart: unlockedNewPart,
                                highlightProgress: yurtProg,
                                hearthActive: c.streak > 0,
                                width: 184,
                                height: 152,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Opacity(
                          opacity: textT,
                          child: Transform.translate(
                            offset: Offset(0, (1 - textT) * 10),
                            child: Column(
                              children: [
                                Text(
                                  AppCopy.tr(
                                    lang,
                                    kk: 'Сабақ аяқталды!',
                                    ru: 'Урок пройден!',
                                    en: 'Lesson complete!',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: qc.amberSoft,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: qc.amber.withValues(alpha: 0.45)),
                                  ),
                                  child: Text(
                                    unlockedNewPart != null
                                        ? AppCopy.tr(
                                            lang,
                                            kk: 'Жаңа бөлік ашылды: ${_yurtPartName(lang, unlockedNewPart)}',
                                            ru: 'Открыта часть юрты: ${_yurtPartName(lang, unlockedNewPart)}',
                                            en: 'Unlocked yurt part: ${_yurtPartName(lang, unlockedNewPart)}',
                                          )
                                        : AppCopy.tr(
                                            lang,
                                            kk: 'Киіз үй: $_newYurtParts / 4 бөлік',
                                            ru: 'Моя юрта: $_newYurtParts / 4 частей',
                                            en: 'My Yurt: $_newYurtParts / 4 parts',
                                          ),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: qc.amberLip,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            _CelebrateCard(
                              scale: fireT,
                              opacity: segment(0.58, 0.72),
                              icon: HearthFireIcon(active: c.streak > 0, size: 32),
                              value: AppCopy.tr(
                                lang,
                                kk: '${c.streak} күн',
                                ru: '${c.streak} дн.',
                                en: '${c.streak} d',
                              ),
                              color: qc.amber,
                            ),
                            const SizedBox(width: 10),
                            _CelebrateCard(
                              scale: xpT,
                              opacity: segment(0.68, 0.80),
                              icon: Icon(Icons.bolt_rounded, color: qc.accent, size: 32),
                              value: '+$_earnedXp XP',
                              color: qc.accentInk,
                            ),
                            const SizedBox(width: 10),
                            _CelebrateCard(
                              scale: scoreT,
                              opacity: segment(0.76, 0.88),
                              icon: Icon(Icons.track_changes_rounded, color: qc.danger, size: 30),
                              value: '$_correctCount / $total',
                              color: qc.ink,
                            ),
                          ],
                        ),
                        const Spacer(),
                        Opacity(
                          opacity: btnT,
                          child: TactileButton(
                            height: 54,
                            backgroundColor: qc.accent,
                            lipColor: qc.accentLip,
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              AppCopy.tr(lang, kk: 'Келесі', ru: 'Дальше', en: 'Continue'),
                              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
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
                    const Center(child: BarysMascot(mood: BarysMood.sad, size: 120)),
                    const SizedBox(height: 10),
                    Text(
                      AppCopy.tr(lang, kk: 'Жүректер таусылды', ru: 'Жизни закончились', en: 'Out of hearts'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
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
                        AppCopy.tr(lang, kk: 'Жүректерді толтыру (5)', ru: 'Восстановить (5)', en: 'Refill hearts (5)'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TactileButton(
                      backgroundColor: qc.surface,
                      lipColor: qc.borderStrong,
                      borderColor: qc.border,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        AppCopy.tr(lang, kk: 'Жолға оралу', ru: 'К пути', en: 'Back to path'),
                        style: TextStyle(color: qc.ink, fontWeight: FontWeight.w700),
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

    final q = widget.lesson.questions[_qIndex];
    final isCorrect = _checked && _selected == q.correctIndex;
    final isBookmarked = c.bookmarks.contains(q.id);
    final progress = (_qIndex + (_checked ? 1 : 0)) / total;

    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                // Runner header
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: qc.border)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppCopy.subjectShort(lang, q.subject),
                                  style: monoStyle(size: 11, color: qc.inkMuted),
                                ),
                                Text(
                                  '${_qIndex + 1} / $total',
                                  style: monoStyle(size: 11, color: qc.inkMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 10,
                                backgroundColor: qc.surfaceSoft,
                                valueColor: AlwaysStoppedAnimation(subColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          LifeGlyph(count:c.hearts),
                          const SizedBox(width: 4),
                          Text('${c.hearts}', style: monoStyle(size: 13, color: qc.danger)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable body
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(q.id),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: subSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                AppCopy.subjectFull(lang, q.subject),
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: subColor),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () {
                                c.toggleBookmark(q.id);
                                setState(() {});
                              },
                              icon: Icon(
                                isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                color: isBookmarked ? qc.amber : qc.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        if (q.context != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: qc.surfaceSoft,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: qc.border, width: 1.4),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  q.context!.title.of(lang),
                                  style: monoStyle(size: 11, color: qc.inkMuted),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  q.context!.body.of(lang),
                                  style: const TextStyle(fontSize: 14.5, height: 1.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Text(
                          q.prompt.of(lang),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.28,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (q.term != null) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () => setState(() => _termOpen = !_termOpen),
                              icon: const Icon(Icons.info_outline_rounded, size: 16),
                              label: Text(q.term!.word.of(lang)),
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(color: qc.borderStrong),
                                foregroundColor: qc.ink,
                              ),
                            ),
                          ),
                          if (_termOpen)
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: qc.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: qc.border),
                              ),
                              child: Text(
                                q.term!.definition.of(lang),
                                style: TextStyle(fontSize: 13.5, color: qc.inkMuted),
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        for (var i = 0; i < q.options.length; i++) ...[
                          OptionButton(
                            index: i,
                            label: q.options[i].of(lang),
                            selected: !_checked && _selected == i,
                            isCorrectAnswer: _checked && i == q.correctIndex,
                            isWrongPicked: _checked && _selected == i && i != q.correctIndex,
                            onTap: _checked ? null : () => setState(() => _selected = i),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (_checked) ...[
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isCorrect ? qc.accentSoft : qc.dangerSoft,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isCorrect ? qc.accent : qc.danger,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BarysMascot(
                                  mood: isCorrect ? BarysMood.celebrating : BarysMood.sad,
                                  size: 62,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isCorrect
                                            ? AppCopy.tr(lang, kk: 'Дұрыс!', ru: 'Верно!', en: 'Correct!')
                                            : AppCopy.tr(lang, kk: 'Қате', ru: 'Ошибка', en: 'Not quite'),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: isCorrect ? qc.accentInk : qc.danger,
                                        ),
                                      ),
                                      if (!isCorrect) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '${AppCopy.tr(lang, kk: 'Дұрыс жауап:', ru: 'Правильный ответ:', en: 'Correct answer:')} ${q.options[q.correctIndex].of(lang)}',
                                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        q.explanation.of(lang),
                                        style: const TextStyle(fontSize: 13.5, height: 1.45),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          AskBarysButton(
                            controller: c,
                            subject: q.subject,
                            contextId: q.id,
                            mistake: !isCorrect,
                            picked: q.options[_selected!].of(
                              lang == 'kk' ? 'kk' : 'ru',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom action footer
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: BoxDecoration(
                    color: qc.canvas,
                    border: Border(top: BorderSide(color: qc.border)),
                  ),
                  child: !_checked
                      ? TutorButton.course(c, q).beside(
                          TactileButton(
                            backgroundColor: qc.accent,
                            lipColor: qc.accentLip,
                            onPressed: _selected == null ? null : _check,
                            child: Text(
                              AppCopy.tr(lang, kk: 'Тексеру', ru: 'Проверить', en: 'Check'),
                              style: TextStyle(
                                color: _selected == null ? qc.inkSubtle : Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      : TactileButton(
                          backgroundColor: isCorrect ? qc.accent : qc.danger,
                          lipColor: isCorrect ? qc.accentLip : qc.dangerLip,
                          onPressed: _next,
                          child: Text(
                            _qIndex == total - 1
                                ? AppCopy.tr(lang, kk: 'Нәтижені көру', ru: 'Итог урока', en: 'View summary')
                                : AppCopy.tr(lang, kk: 'Келесі', ru: 'Дальше', en: 'Continue'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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

class _CelebrateCard extends StatelessWidget {
  const _CelebrateCard({
    required this.icon,
    required this.value,
    required this.color,
    this.scale = 1.0,
    this.opacity = 1.0,
  });

  final Widget icon;
  final String value;
  final Color color;
  final double scale;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Expanded(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.only(bottom: 3),
            decoration: BoxDecoration(
              color: qc.borderStrong,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              decoration: BoxDecoration(
                color: qc.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: qc.border, width: 1.4),
              ),
              child: Column(
                children: [
                  SizedBox(height: 34, child: Center(child: icon)),
                  const SizedBox(height: 6),
                  Text(value, style: monoStyle(size: 14.5, color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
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
      builder: (_) => LessonScreen(controller: c, lesson: lesson),
    ),
  );
}
