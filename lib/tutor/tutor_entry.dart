import '../data/models.dart';
import 'quiz_hint.dart';
import 'package:flutter/material.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import 'tutor_screen.dart';

class AskBarysButton extends StatelessWidget {
  const AskBarysButton({
    super.key,
    required this.controller,
    required this.subject,
    required this.contextId,
    this.picked,
    this.mistake = false,
    this.inQuiz = false,
    this.hintQuestion,
  });

  final QadamController controller;
  final String subject, contextId;
  final String? picked;
  final bool mistake, inQuiz;
  final QuestionItem? hintQuestion;
  bool get hintOnly => hintQuestion != null;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final locked = controller.mockExamActive;
      final kk = controller.lang == 'kk';
      return TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: context.qc.accentInk,
          backgroundColor: context.qc.accentSoft,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: locked
            ? const Icon(Icons.lock_outline, size: 18)
            : Image.asset(
                BarysMascot.assetFor(BarysMood.greeting),
                width: 28,
                height: 28,
              ),
        label: Text(
          locked
              ? (kk ? 'ҰБТ-дан кейін' : 'После пробного ЕНТ')
              : hintOnly
              ? (kk ? 'Барыс AI · Кеңес' : 'Барыс AI · Подсказка')
              : inQuiz
              ? (mistake
                    ? (kk
                          ? 'Барыс AI · Қатені талдау'
                          : 'Барыс AI · Разобрать ошибку')
                    : (kk ? 'Барыс AI · Түсіндіру' : 'Барыс AI · Объяснить'))
              : (kk ? 'Барыстан сұра' : 'Спросить Барыса'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        onPressed: locked
            ? null
            : () {
                if (controller.mockExamActive) return;
                if (hintOnly) {
                  showQuizHint(context, controller, hintQuestion!, kk);
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => Scaffold(
                      backgroundColor: context.qc.canvas,
                      body: SafeArea(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: TutorScreen(
                              controller: controller,
                              initialSubject: subject,
                              initialContext: contextId,
                              picked: picked,
                              mistake: mistake,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
      );
    },
  );
}
