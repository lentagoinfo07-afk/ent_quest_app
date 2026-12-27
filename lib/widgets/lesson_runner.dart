import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';
import 'barys_mascot.dart';
import 'motion.dart';
import 'question_card.dart';
import 'option_button.dart';
import 'tactile_widgets.dart';

class LessonRunner extends StatefulWidget {
  const LessonRunner({
    super.key,
    required this.controller,
    required this.question,
    this.continuesPassage = false,
    required this.index,
    required this.total,
    required this.selected,
    required this.checked,
    required this.onSelect,
    required this.onCheck,
    required this.onNext,
    this.lessonNumber,
  });
  final QadamController controller;
  final QuestionItem question;
  final bool continuesPassage;
  final int index, total;
  final int? selected;
  final bool checked;
  final ValueChanged<int> onSelect;
  final VoidCallback onCheck, onNext;
  final int? lessonNumber;
  @override
  State<LessonRunner> createState() => _LessonRunnerState();
}

class _LessonRunnerState extends State<LessonRunner> {
  bool _termOpen = false;
  @override
  Widget build(BuildContext context) {
    final c = widget.controller, q = widget.question, qc = context.qc;
    final lang = c.lang;
    final subColor = qc.subjectColor(q.subject);
    final index = widget.index,
        total = widget.total,
        selected = widget.selected,
        checked = widget.checked;
    final isCorrect = checked && selected == q.correctIndex;
    final isBookmarked = c.bookmarks.contains(q.id);
    final progress = (index + (checked ? 1 : 0)) / total;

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
                      const CloseButton(),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppCopy.subjectShort(lang, q.subject),
                                  style: monoStyle(
                                    size: 11,
                                    color: qc.inkMuted,
                                  ),
                                ),
                                Text(
                                  '${index + 1} / $total',
                                  style: monoStyle(
                                    size: 11,
                                    color: qc.inkMuted,
                                  ),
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
                      if (widget.lessonNumber != null)
                        Text(
                          AppCopy.lessonNum(lang, widget.lessonNumber!),
                          style: monoStyle(size: 12, color: subColor),
                        )
                      else
                        Row(
                          children: [
                            LifeGlyph(count: c.hearts),
                            const SizedBox(width: 4),
                            Text(
                              '${c.hearts}',
                              style: monoStyle(size: 13, color: qc.danger),
                            ),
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
                        if (q.context != null && q.subject == 'reading')
                          ReadingPassage(
                            key: ValueKey('passage-${q.id}'),
                            title: q.context!.title.of(lang),
                            body: q.context!.body.of(lang),
                            open: !widget.continuesPassage,
                          )
                        else if (q.context != null) ...[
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
                                  style: monoStyle(
                                    size: 11,
                                    color: qc.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  q.context!.body.of(lang),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    height: 1.5,
                                  ),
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
                          action: IconButton(
                            onPressed: () {
                              c.toggleBookmark(q.id);
                              setState(() {});
                            },
                            icon: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: isBookmarked ? qc.amber : qc.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AskBarysButton(
                          controller: c,
                          subject: q.subject,
                          contextId: q.id,
                          inQuiz: true,
                          hintQuestion: checked ? null : q,
                          mistake: checked && !isCorrect,
                          picked: checked && !isCorrect
                              ? q.options[selected!].of(
                                  lang == 'kk' ? 'kk' : 'ru',
                                )
                              : null,
                        ),
                        if (checked && q.term != null) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  setState(() => _termOpen = !_termOpen),
                              icon: const Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                              ),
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
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: qc.inkMuted,
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        for (var i = 0; i < q.options.length; i++) ...[
                          OptionButton(
                            index: i,
                            label: q.options[i].of(lang),
                            selected: !checked && selected == i,
                            showWrongPick: checked && !isCorrect,
                            isCorrectAnswer: checked && i == q.correctIndex,
                            isWrongPicked:
                                checked && selected == i && i != q.correctIndex,
                            onTap: checked ? null : () => widget.onSelect(i),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (checked) ...[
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
                                  mood: isCorrect
                                      ? BarysMood.celebrating
                                      : BarysMood.sad,
                                  size: 62,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isCorrect
                                            ? AppCopy.tr(
                                                lang,
                                                kk: 'Дұрыс!',
                                                ru: 'Верно!',
                                                en: 'Correct!',
                                              )
                                            : AppCopy.tr(
                                                lang,
                                                kk: 'Қате',
                                                ru: 'Ошибка',
                                                en: 'Not quite',
                                              ),
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: isCorrect
                                              ? qc.accentInk
                                              : qc.danger,
                                        ),
                                      ),
                                      if (!isCorrect) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '${AppCopy.tr(lang, kk: 'Дұрыс жауап:', ru: 'Правильный ответ:', en: 'Correct answer:')} ${q.options[q.correctIndex].of(lang)}',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Text(
                                        q.explanation.of(lang),
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                  child: !checked
                      ? TactileButton(
                          backgroundColor: qc.accent,
                          lipColor: qc.accentLip,
                          onPressed: selected == null ? null : widget.onCheck,
                          child: Text(
                            AppCopy.tr(
                              lang,
                              kk: 'Тексеру',
                              ru: 'Проверить',
                              en: 'Check',
                            ),
                            style: TextStyle(
                              color: selected == null
                                  ? qc.inkSubtle
                                  : Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : TactileButton(
                          backgroundColor: isCorrect ? qc.accent : qc.danger,
                          lipColor: isCorrect ? qc.accentLip : qc.dangerLip,
                          onPressed: widget.onNext,
                          child: Text(
                            index == total - 1
                                ? AppCopy.tr(
                                    lang,
                                    kk: 'Нәтижені көру',
                                    ru: 'Итог урока',
                                    en: 'View summary',
                                  )
                                : AppCopy.tr(
                                    lang,
                                    kk: 'Келесі',
                                    ru: 'Дальше',
                                    en: 'Continue',
                                  ),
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
