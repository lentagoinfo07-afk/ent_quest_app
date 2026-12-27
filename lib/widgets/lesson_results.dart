import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';
import 'score_hero.dart';
import 'yurt_widget.dart';

typedef MissedAnswer = ({QuestionItem question, String picked});

class LessonResults extends StatelessWidget {
  const LessonResults({
    super.key,
    required this.controller,
    required this.subject,
    required this.title,
    required this.total,
    required this.errors,
    required this.retry,
    required this.restart,
    this.xp,
    this.newPart,
    this.review = false,
  });
  final QadamController controller;
  final String subject, title;
  final int total;
  final List<MissedAnswer> errors;
  final VoidCallback retry, restart;
  final int? xp, newPart;
  final bool review;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc, lang = controller.lang;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final correct = total - errors.length;

    final perfect = errors.isEmpty;
    final tone = qc.subjectColor(subject);
    final deep = QadamColors.light.subjectLip(subject);
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 700);
    Widget stat(String label, int value, Color ink, IconData icon) => Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: ink),
              const SizedBox(width: 5),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: qc.ink,
                ),
              ),
            ],
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: qc.inkMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    final card = BoxDecoration(
      color: qc.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: qc.border),
    );
    void close() => Navigator.pop(context);
    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          review
                              ? tr(
                                  'Қайталау нәтижесі',
                                  'Итоги повторения',
                                  'Review results',
                                )
                              : tr(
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
                      CloseButton(onPressed: close),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                    children: [
                      ScoreHero(
                        lang: lang,
                        label: AppCopy.subjectFull(lang, subject),
                        title: title,
                        correct: correct,
                        total: total,
                        color: QadamColors.light.subjectColor(subject),
                        deep: deep,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 6,
                        ),
                        decoration: card,
                        child: Row(
                          children: [
                            stat(
                              tr('Дұрыс', 'Верно', 'Correct'),
                              correct,
                              qc.accent,
                              Icons.check_circle_rounded,
                            ),
                            SizedBox(
                              height: 38,
                              child: VerticalDivider(color: qc.border),
                            ),
                            stat(
                              tr('Қате', 'Ошибки', 'Incorrect'),
                              errors.length,
                              qc.danger,
                              Icons.cancel_rounded,
                            ),
                            SizedBox(
                              height: 38,
                              child: VerticalDivider(color: qc.border),
                            ),
                            stat(
                              tr('Барлығы', 'Всего', 'Total'),
                              total,
                              tone,
                              Icons.fact_check_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (xp != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: card,
                          child: Row(
                            children: [
                              Icon(Icons.bolt_rounded, color: qc.amber),
                              Text(
                                '+$xp XP',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.local_fire_department_rounded,
                                color: qc.history,
                              ),
                              Text(
                                tr(
                                  '${controller.streak} күн',
                                  '${controller.streak} дн.',
                                  '${controller.streak} d',
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (newPart != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          decoration: card,
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              TweenAnimationBuilder<double>(
                                duration: motion,
                                tween: Tween(begin: 0, end: 1),
                                builder: (_, v, child) => YurtWidget(
                                  unlockedParts: newPart!,
                                  highlightedPart: newPart,
                                  highlightProgress: v,
                                  width: 82,
                                  height: 70,
                                  hearthActive: controller.streak > 0,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  tr(
                                    'Киіз үйдің жаңа бөлігі ашылды!',
                                    'Открыта новая часть юрты!',
                                    'New yurt part unlocked!',
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (perfect)
                        Row(
                          children: [
                            Icon(Icons.emoji_events_rounded, color: qc.amber),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tr(
                                  'Барлық жауап дұрыс!',
                                  'Все ответы верны!',
                                  'Every answer is correct!',
                                ),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        Text(
                          tr(
                            'Қателерді талдау',
                            'Разбор ошибок',
                            'Review mistakes',
                          ),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final error in errors)
                          Container(
                            margin: const EdgeInsets.only(top: 10),
                            decoration: card,
                            child: ExpansionTile(
                              key: PageStorageKey(error.question.id),
                              shape: const Border(),
                              collapsedShape: const Border(),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                16,
                              ),
                              expandedCrossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              title: Text(
                                error.question.prompt.of(lang),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: qc.ink,
                                ),
                              ),
                              children: [
                                for (final row in [
                                  (false, error.picked),
                                  (
                                    true,
                                    error
                                        .question
                                        .options[error.question.correctIndex]
                                        .of(lang),
                                  ),
                                ])
                                  Container(
                                    margin: const EdgeInsets.only(top: 6),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: row.$1
                                          ? qc.accentSoft
                                          : qc.dangerSoft,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          row.$1
                                              ? Icons.check_circle_rounded
                                              : Icons.cancel_rounded,
                                          color: row.$1 ? qc.accent : qc.danger,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(row.$2)),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                Text(
                                  error.question.explanation.of(lang),
                                  style: const TextStyle(height: 1.45),
                                ),
                                const SizedBox(height: 10),
                                AskBarysButton(
                                  controller: controller,
                                  subject: subject,
                                  contextId: error.question.id,
                                  mistake: true,
                                  picked: error.picked,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  decoration: BoxDecoration(
                    color: qc.surface,
                    border: Border(top: BorderSide(color: qc.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: perfect ? close : retry,
                        style: FilledButton.styleFrom(
                          backgroundColor: deep,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          perfect ? Icons.check_rounded : Icons.refresh_rounded,
                        ),
                        label: Text(
                          perfect
                              ? tr('Аяқтау', 'Завершить', 'Finish')
                              : tr(
                                  'Қателерді қайталау',
                                  'Повторить ошибки',
                                  'Retry mistakes',
                                ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: restart,
                        child: Text(
                          tr(
                            'Тестті қайта тапсыру',
                            'Пройти тест заново',
                            'Restart quiz',
                          ),
                          style: TextStyle(
                            color: tone,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
