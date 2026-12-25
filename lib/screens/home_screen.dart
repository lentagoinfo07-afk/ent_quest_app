import 'package:flutter/material.dart';

import '../data/i18n.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/motion.dart';
import '../widgets/tactile_widgets.dart';
import '../widgets/yurt_widget.dart';
import 'history5_screen.dart';
import 'lesson_screen.dart';
import 'review_screen.dart';
import 'yurt_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});
  final QadamController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openSections() {
    final c = widget.controller;
    final list = c.content!.forSubject(c.activeSubject);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      elevation: 0,
      showDragHandle: true,
      backgroundColor: context.qc.surface,
      builder: (sheet) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: list.length,
        itemBuilder: (_, index) {
          final item = list[index];
          final done = item.lessons
              .where((l) => c.completedLessons.containsKey(l.id))
              .length;
          return ListTile(
            selected: item == c.section,
            selectedColor: context.qc.accentInk,
            leading: Icon(
              c.complete(item) ? Icons.check_circle : Icons.menu_book_outlined,
            ),
            title: Text(item.title.of(c.lang)),
            trailing: Text('$done/${item.lessons.length}'),
            onTap: () {
              c.selectSection(item);
              Navigator.pop(sheet);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = widget.controller;
    final bundle = c.content!;
    final lang = c.lang;
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final id = c.activeSubject;
    final section = c.section;
    final units = section.lessons;
    final lesson = units.firstWhere(
      (l) => !c.completedLessons.containsKey(l.id),
      orElse: () => units.last,
    );
    final current = units.indexOf(lesson);
    final parts = c.unlockedYurtParts;
    final errors = c.mistakes.length;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return FlatControls(
      child: Column(
        children: [
          QadamTopBar(lang: lang, streak: c.streak, xp: c.xp, hearts: c.hearts),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Row(
                  children: [
                    for (final subject in bundle.subjects) ...[
                      if (subject != bundle.subjects.first)
                        const SizedBox(width: 8),
                      Expanded(child: _subjectTab(subject)),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: duration,
                  child: _CurrentLesson(
                    key: ValueKey(lesson.id),
                    lesson: lesson,
                    lang: lang,
                    repeat: c.completedLessons.containsKey(lesson.id),
                    onStart: () => openLesson(context, c, lesson),
                  ),
                ),
                const SizedBox(height: 8),
                if (id == 'history') ...[
                  _ResourceRow(
                    icon: Icon(Icons.menu_book_rounded, color: qc.history),
                    title: tr(
                      '5-сынып · Параграфтар',
                      '5 класс · База параграфов',
                      'Grade 5 · Textbook (RU)',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => History5Screen(controller: c),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: qc.border),
                ],
                if (errors > 0) ...[
                  _ResourceRow(
                    icon: Icon(Icons.replay_rounded, color: qc.danger),
                    title: tr('Қателер', 'Повторить ошибки', 'Review mistakes'),
                    detail: tr(
                      '$errors сұрақ',
                      '$errors вопр. на разбор',
                      '$errors to review',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ReviewScreen(controller: c),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: qc.border),
                ],
                _ResourceRow(
                  icon: const BarysMascot(
                    mood: BarysMood.greeting,
                    interactive: false,
                    size: 40,
                  ),
                  title: tr('Киіз үйім', 'Моя юрта', 'My yurt'),
                  detail: tr(
                    '$parts/4 бөлік ашық',
                    'Открыто $parts/4 частей',
                    '$parts/4 unlocked',
                  ),
                  trailing: YurtWidget(
                    unlockedParts: parts,
                    width: 56,
                    height: 48,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => YurtScreen(controller: c),
                    ),
                  ),
                ),
                Divider(height: 1, color: qc.border),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: duration,
                        child: Align(
                          key: ValueKey(section.id),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            section.title.of(lang),
                            style: TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              letterSpacing: -.3,
                              fontWeight: FontWeight.w700,
                              color: qc.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _openSections,
                      style: TextButton.styleFrom(
                        foregroundColor: qc.accentInk,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(
                        tr('Бөлімдер', 'Все разделы', 'All sections'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < units.length; i++)
                  _lessonRow(
                    units[i],
                    first: i == 0,
                    last: i == units.length - 1,
                    unlocked:
                        i <= current ||
                        c.completedLessons.containsKey(units[i].id),
                  ),
                if (c.complete(section))
                  OutlinedButton.icon(
                    onPressed: () => c.setTab(1),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(
                      tr('Тесттерге өту', 'Перейти к тестам', 'Go to tests'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subjectTab(SubjectMeta subject) {
    final qc = context.qc;
    final c = widget.controller;
    final id = subject.id;
    final active = c.activeSubject == id;
    final done = c.completedLessonsForSubject(id);
    final total = c.content!.lessons.where((l) => l.subject == id).length;
    final shade = qc.subjectColor(id);
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? qc.subjectSoft(id) : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => c.setSubject(id),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppCopy.subjectShort(c.lang, id),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? qc.ink : qc.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$done/$total · ${AppCopy.ptsShort(c.lang, subject.entPoints)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: qc.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  color: shade,
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: active
                      ? shade.withValues(alpha: .24)
                      : qc.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lessonRow(
    LessonRef lesson, {
    required bool first,
    required bool last,
    required bool unlocked,
  }) {
    final c = widget.controller;
    final qc = context.qc;
    final record = c.completedLessons[lesson.id];
    final line = ColoredBox(color: qc.borderStrong);
    return Semantics(
      button: true,
      enabled: unlocked,
      child: InkWell(
        onTap: unlocked ? () => openLesson(context, c, lesson) : null,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            if (!first || !last)
              Positioned(
                left: 19,
                top: 0,
                bottom: 0,
                width: 2,
                child: Column(
                  children: [
                    Expanded(child: first ? const SizedBox() : line),
                    Expanded(child: last ? const SizedBox() : line),
                  ],
                ),
              ),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !unlocked
                        ? qc.surfaceSoft
                        : record == null
                        ? qc.subjectLip(lesson.subject)
                        : qc.accentLip,
                  ),
                  child: LessonGlyph(
                    key: ValueKey(lesson.id),
                    open: unlocked,
                    done: record != null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                AppCopy.lessonNum(c.lang, lesson.lessonNumber),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: qc.inkMuted,
                                ),
                              ),
                            ),
                            if (unlocked)
                              StarsRow(stars: record?.stars ?? 0)
                            else
                              Text(
                                AppCopy.tr(
                                  c.lang,
                                  kk: 'Жабық',
                                  ru: 'Закрыт',
                                  en: 'Locked',
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: qc.inkMuted,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lesson.title.of(c.lang),
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: unlocked ? qc.ink : qc.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentLesson extends StatelessWidget {
  const _CurrentLesson({
    super.key,
    required this.lesson,
    required this.lang,
    required this.repeat,
    required this.onStart,
  });

  final LessonRef lesson;
  final String lang;
  final bool repeat;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final id = lesson.subject;
    final count = lesson.ids.length;
    final minutes = (count * .6).ceil();
    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final day = repeat
        ? tr('Қайталау', 'Повторение', 'Review')
        : tr('Бүгін', 'Сегодня', 'Today');
    final action = repeat
        ? tr('Қайталау', 'Повторить урок', 'Repeat lesson')
        : tr('Сабақты бастау', 'Начать урок', 'Start lesson');
    final details = tr(
      '$count сұрақ · $minutes мин',
      'Вопросов: $count · $minutes мин',
      '$count questions · $minutes min',
    );
    final button = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: qc.ink,
        foregroundColor: qc.canvas,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            repeat ? Icons.replay_rounded : Icons.play_arrow_rounded,
            size: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              action,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    final illustration = Container(
      width: 96,
      height: 80,
      decoration: BoxDecoration(
        color: qc.subjectColor(id),
        borderRadius: BorderRadius.circular(14),
      ),
      child: SubjectHeroSvg(subjectId: id),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: qc.subjectSoft(id),
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 288 ||
              MediaQuery.textScalerOf(context).scale(16) > 18;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: qc.subjectColor(id),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$day · ${AppCopy.lessonNum(lang, lesson.lessonNumber)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: qc.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                lesson.title.of(lang),
                style: TextStyle(
                  fontSize: 24,
                  height: 1.16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.55,
                  color: qc.ink,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          details,
                          style: TextStyle(
                            fontSize: 14,
                            color: qc.inkMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (!stacked) ...[const SizedBox(height: 8), button],
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  illustration,
                ],
              ),
              if (stacked) ...[const SizedBox(height: 16), button],
            ],
          );
        },
      ),
    );
  }
}

class _ResourceRow extends StatelessWidget {
  const _ResourceRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.trailing,
  });

  final Widget icon;
  final String title;
  final String? detail;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox.square(dimension: 40, child: Center(child: icon)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: qc.ink,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: TextStyle(fontSize: 13, color: qc.inkMuted),
                      ),
                  ],
                ),
              ),
              ?trailing,
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: qc.inkMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
