import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../tutor/tutor_entry.dart';
import '../widgets/tactile_widgets.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.controller});
  final QadamController controller;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = widget.controller;
    final lang = c.lang;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final ids = c.mistakes
            .where(c.content!.byQuestion.containsKey)
            .toList();
        final pages = (ids.length / 20).ceil();
        final index = page.clamp(0, pages > 0 ? pages - 1 : 0);
        return FutureBuilder(
          future: c.content!.questions(ids.skip(index * 20).take(20)),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Scaffold(
                appBar: AppBar(),
                body: Center(
                  child: TextButton(
                    onPressed: () => setState(() {}),
                    child: Text(
                      AppCopy.tr(
                        lang,
                        kk: 'Қайталау',
                        ru: 'Загрузить снова',
                        en: 'Retry',
                      ),
                    ),
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final liveItems = snapshot.requireData;
            return Scaffold(
              bottomNavigationBar: pages < 2
                  ? null
                  : SafeArea(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: index == 0
                                ? null
                                : () => setState(() => page = index - 1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('${index + 1} / $pages'),
                          IconButton(
                            onPressed: index + 1 >= pages
                                ? null
                                : () => setState(() => page = index + 1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
              backgroundColor: qc.canvas,
              appBar: AppBar(
                backgroundColor: qc.canvas,
                surfaceTintColor: Colors.transparent,
                title: Text(
                  AppCopy.tr(
                    lang,
                    kk: 'Қателерді қайталау',
                    ru: 'Повторение ошибок',
                    en: 'Review mistakes',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: liveItems.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 52,
                                color: qc.accent,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                AppCopy.tr(
                                  lang,
                                  kk: 'Қазір қате сұрақ жоқ.',
                                  ru: 'Ошибок пока нет.',
                                  en: 'No mistakes queued right now.',
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: qc.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: liveItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, i) {
                            final q = liveItems[i];
                            final subColor = qc.subjectColor(q.subject);
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: qc.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: qc.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: qc.subjectSoft(q.subject),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          AppCopy.subjectShort(lang, q.subject),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: subColor,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${i + 1} / ${liveItems.length}',
                                        style: monoStyle(
                                          size: 12,
                                          color: qc.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    q.prompt.of(lang),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: qc.accentSoft,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: qc.accent.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      '${AppCopy.tr(lang, kk: 'Дұрыс жауап', ru: 'Правильный ответ', en: 'Correct')}: ${q.options[q.correctIndex].of(lang)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: qc.accentInk,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    q.explanation.of(lang),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: qc.inkMuted,
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  AskBarysButton(
                                    controller: c,
                                    subject: q.subject,
                                    contextId: q.id,
                                    mistake: true,
                                  ),
                                  const SizedBox(height: 12),
                                  TactileButton(
                                    height: 42,
                                    lipHeight: 3,
                                    backgroundColor: qc.surfaceSoft,
                                    lipColor: qc.borderStrong,
                                    onPressed: () => c.clearMistake(q.id),
                                    child: Text(
                                      AppCopy.tr(
                                        lang,
                                        kk: 'Меңгердім',
                                        ru: 'Разобрался',
                                        en: 'Got it',
                                      ),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: qc.ink,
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
            );
          },
        );
      },
    );
  }
}
