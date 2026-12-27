import '../data/models.dart';
import 'package:flutter/material.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';

import '../state/qadam_controller.dart';

Future<String?> requestQuizHint(
  QadamController controller,
  QuestionItem question,
  bool kk,
) async {
  final owner = controller.tutorOwner;
  bool allowed() =>
      !controller.mockExamActive &&
      controller.tutorOwner == owner &&
      controller.supabase.tutorAvailable;
  if (!allowed()) return null;
  try {
    final result = await controller.supabase.askBarys({
      'action': 'hint',
      'lang': kk ? 'kk' : 'ru',
      'subject': question.subject,
      'contextId': question.id,
      'message': '',
    });
    if (!allowed() ||
        result == null ||
        result['blocked'] != false ||
        result['contextId'] != question.id) {
      return null;
    }
    final hint = result['hint'];
    if (hint is String &&
        hint.length >= 15 &&
        hint.length <= 180 &&
        RegExp(
          r'^[а-яёәғқңөұүһі ,—–-]+\?$',
          caseSensitive: false,
        ).hasMatch(hint)) {
      String compact(String s) =>
          s.toLowerCase().replaceAll(RegExp(r'[^а-яёәғқңөұүһіa-z0-9]'), '');
      final text = compact(hint);
      for (final option in question.options) {
        final token = compact(option.of(kk ? 'kk' : 'ru'));
        if (token.isNotEmpty && text.contains(token)) return null;
      }
      return hint;
    }
  } catch (_) {
    // Never fall back to an explanation before grading.
  }
  return null;
}

Future<void> showQuizHint(
  BuildContext context,
  QadamController controller,
  QuestionItem question,
  bool kk,
) {
  final qc = context.qc;
  final subject = question.subject;
  final owner = controller.tutorOwner;
  var pending = requestQuizHint(controller, question, kk);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: qc.surface,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const BarysMascot(mood: BarysMood.greeting, size: 52),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    kk ? 'Барыстың кеңесі' : 'Подсказка Барыса',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: qc.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: qc.subjectSoft(subject),
                borderRadius: BorderRadius.circular(18),
              ),
              child: StatefulBuilder(
                builder: (context, refresh) => ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    if (controller.mockExamActive ||
                        owner != controller.tutorOwner ||
                        !controller.supabase.tutorAvailable) {
                      return Text(
                        controller.mockExamActive
                            ? (kk
                                  ? 'ҰБТ аяқталған соң қолжетімді'
                                  : 'Доступно после ЕНТ')
                            : (kk
                                  ? 'Кеңес алу үшін Барыс AI қосылған аккаунтқа кір.'
                                  : 'Для подсказок войди в аккаунт с доступом к Барыс AI.'),
                      );
                    }
                    return FutureBuilder<String?>(
                      future: pending,
                      builder: (context, state) {
                        if (state.connectionState != ConnectionState.done) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (state.data == null) {
                          return Column(
                            children: [
                              Text(
                                kk
                                    ? 'Барыс әзірге кеңес дайындай алмады.'
                                    : 'Пока не удалось подготовить подсказку.',
                              ),
                              TextButton(
                                onPressed: () => refresh(() {
                                  pending = requestQuizHint(
                                    controller,
                                    question,
                                    kk,
                                  );
                                }),
                                child: Text(kk ? 'Қайталау' : 'Повторить'),
                              ),
                            ],
                          );
                        }
                        return Text(
                          state.data!,
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.45,
                            color: qc.ink,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              kk
                  ? 'Толық түсіндірме жауапты тексергеннен кейін ашылады.'
                  : 'Полное объяснение откроется после проверки ответа.',
              style: TextStyle(color: qc.inkMuted, height: 1.4),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(sheet),
              style: FilledButton.styleFrom(
                backgroundColor: QadamColors.light.subjectLip(subject),
                minimumSize: const Size(0, 48),
              ),
              child: Text(kk ? 'Сұраққа оралу' : 'К вопросу'),
            ),
          ],
        ),
      ),
    ),
  );
}
