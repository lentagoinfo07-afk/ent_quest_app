import '../widgets/motion.dart';
import 'history5_screen.dart';
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/yurt_widget.dart';
import '../widgets/tactile_widgets.dart';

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
  void _openMistakes() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReviewScreen(controller: widget.controller),
      ),
    );
  }

  void _openYurt() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => YurtScreen(controller: widget.controller),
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
    final count = lesson.ids.length;
    final minutes = (count * .6).ceil();
    bool unlocked(int i) =>
        i <= units.indexOf(lesson) ||
        c.completedLessons.containsKey(units[i].id);
    final record = c.completedLessons[lesson.id];

    final color = qc.subjectColor(id);
    final lip = qc.subjectLip(id);
    final parts = c.unlockedYurtParts;
    final errors = c.mistakes.length;
    void start() => openLesson(context, c, lesson);
    Widget badge(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(text, style: monoStyle(size: 11, color: Colors.white)),
    );
    return Column(
      children: [
        QadamTopBar(lang: c.lang, streak: c.streak, xp: c.xp, hearts: c.hearts),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
            children: [
              Row(
                children: [
                  for (final subject in bundle.subjects) ...[
                    if (subject != bundle.subjects.first)
                      const SizedBox(width: 8),
                    Expanded(
                      child: Builder(
                        builder: (_) {
                          final active = id == subject.id;
                          final done = c.completedLessonsForSubject(subject.id);
                          final total = bundle.lessons
                              .where((l) => l.subject == subject.id)
                              .length;
                          final shade = qc.subjectColor(subject.id);
                          final ink = active ? Colors.white : qc.inkMuted;
                          return TactileButton(
                            lipHeight: 0,
                            height: 66,
                            radius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            backgroundColor: active ? shade : qc.surface,
                            lipColor: active
                                ? qc.subjectLip(subject.id)
                                : qc.borderStrong,
                            borderColor: active ? shade : qc.border,
                            onPressed: () => c.setSubject(subject.id),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FittedBox(
                                    child: Text(
                                      AppCopy.subjectShort(lang, subject.id),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: active ? Colors.white : qc.ink,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$done/$total',
                                      style: monoStyle(size: 11, color: ink),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          AppCopy.ptsShort(lang, subject.entPoints),
                                          style: monoStyle(size: 11, color: ink),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                LinearProgressIndicator(
                                  value: done / total,
                                  color: active ? Colors.white : shade,
                                  backgroundColor: active
                                      ? Colors.white30
                                      : qc.surfaceSoft,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              if (id == 'history') ...[
                TactileButton(
                  lipHeight: 0,
                  backgroundColor: qc.surface,
                  lipColor: qc.borderStrong,
                  borderColor: qc.border,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => History5Screen(controller: c),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.menu_book_rounded, color: qc.history),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tr(
                            '5-сынып · Параграфтар',
                            '5 класс · База параграфов',
                            'Grade 5 · Textbook (RU)',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: qc.inkMuted),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: Container(
                  key: ValueKey(lesson.id),
                  padding: const EdgeInsets.fromLTRB(15, 14, 15, 18),
                  decoration: BoxDecoration(
                    color: color,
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
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    badge(
                                      AppCopy.lessonNum(
                                        lang,
                                        lesson.lessonNumber,
                                      ),
                                    ),
                                    badge(AppCopy.subjectShort(lang, id)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  lesson.title.of(lang),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    height: 1.14,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tr(
                                    '$count сұрақ • $minutes мин',
                                    'Вопросов: $count • $minutes мин',
                                    '$count questions • $minutes min',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 92,
                            height: 80,
                            child: SubjectHeroSvg(subjectId: id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TactileButton(
                        lipHeight: 0,
                        height: 46,
                        radius: 14,
                        onPressed: start,
                        backgroundColor: Colors.white,
                        lipColor: lip,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.play_arrow_rounded,
                              color: lip,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                record == null
                                    ? tr(
                                        'Сабақты бастау',
                                        'Начать урок',
                                        'Start lesson',
                                      )
                                    : tr(
                                        'Қайталау',
                                        'Повторить урок',
                                        'Repeat lesson',
                                      ),
                                style: TextStyle(
                                  color: lip,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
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
              const SizedBox(height: 12),
              TactileButton(
                lipHeight: 0,
                height: 66,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onPressed: _openYurt,
                backgroundColor: qc.surface,
                lipColor: qc.borderStrong,
                borderColor: qc.border,
                child: Row(
                  children: [
                    const BarysMascot(mood: BarysMood.greeting, interactive: false, size: 44),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Киіз үйім', 'Моя юрта', 'My yurt'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            tr(
                              '$parts/4 бөлік ашық',
                              'Открыто $parts/4 частей',
                              '$parts/4 unlocked',
                            ),
                            style: monoStyle(size: 11, color: qc.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    YurtWidget(unlockedParts: parts, width: 58, height: 48),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: qc.inkSubtle,
                      size: 20,
                    ),
                  ],
                ),
              ),
              if (errors > 0) ...[
                const SizedBox(height: 12),
                TactileButton(
                  lipHeight: 0,
                  height: 54,
                  radius: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: _openMistakes,
                  backgroundColor: qc.dangerSoft,
                  lipColor: qc.danger.withValues(alpha: .45),
                  borderColor: qc.danger.withValues(alpha: .4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: qc.danger,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.replay_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr(
                                'Қателер',
                                'Повторить ошибки',
                                'Review mistakes',
                              ),
                              style: TextStyle(
                                color: qc.danger,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              tr(
                                '$errors сұрақ',
                                '$errors вопр. на разбор',
                                '$errors to review',
                              ),
                              style: monoStyle(size: 11, color: qc.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        tr('Ашу', 'Открыть', 'Open'),
                        style: TextStyle(
                          color: qc.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 360),
                      child: Align(
                        key: ValueKey(section.id),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          section.title.of(lang),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: color,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final list = bundle.forSubject(id);
                      showModalBottomSheet<void>(
                        context: context,
                        useSafeArea: true,
                        builder: (sheet) => ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          itemCount: list.length,
                          itemBuilder: (_, index) {
                            final item = list[index];
                            final done = item.lessons
                                .where(
                                  (l) => c.completedLessons.containsKey(l.id),
                                )
                                .length;
                            return ListTile(
                              selected: item == section,
                              leading: Icon(
                                c.complete(item)
                                    ? Icons.check_circle
                                    : Icons.menu_book_outlined,
                              ),
                              title: Text(item.title.of(lang)),
                              trailing: Text('$done/${item.lessons.length}'),
                              onTap: () {
                                c.selectSection(item);
                                Navigator.pop(sheet);
                              },
                            );
                          },
                        ),
                      );
                    },
                    child: Text(tr('Бөлімдер', 'Все разделы', 'All sections')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < units.length; i++)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (i < units.length - 1)
                      Positioned(
                        left: 0,
                        top: 30,
                        width: 75,
                        height: 76,
                        child: CustomPaint(
                          painter: ZigzagSegmentPainter(
                            fromX: i.isEven ? 33 : 55,
                            toX: i.isEven ? 55 : 33,
                            color: qc.borderStrong,
                          ),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: i.isEven ? 6 : 28,
                        bottom: 14,
                      ),
                      child: Row(
                        children: [
                          TactileCircleNode(
                            size: 54,
                            color: unlocked(i) ? qc.accent : qc.surfaceSoft,
                            lipColor: unlocked(i)
                                ? qc.accentLip
                                : qc.borderStrong,
                            icon: LessonGlyph(
                              key: ValueKey(units[i].id),
                              open: unlocked(i),
                              done: c.completedLessons.containsKey(units[i].id),
                            ),
                            onTap: unlocked(i)
                                ? () => openLesson(context, c, units[i])
                                : null,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: TactileButton(
                              lipHeight: 0,
                              height: 62,
                              radius: 18,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              onPressed: unlocked(i)
                                  ? () => openLesson(context, c, units[i])
                                  : null,
                              backgroundColor: qc.surface,
                              lipColor: qc.borderStrong,
                              borderColor: qc.border,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        AppCopy.lessonNum(lang, i + 1),
                                        style: monoStyle(
                                          size: 11,
                                          color: unlocked(i)
                                              ? qc.accentInk
                                              : qc.inkMuted,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (unlocked(i))
                                        StarsRow(
                                          stars:
                                              c
                                                  .completedLessons[units[i].id]
                                                  ?.stars ??
                                              0,
                                        )
                                      else
                                        Text(
                                          tr('Жабық', 'Закрыт', 'Locked'),
                                          style: monoStyle(
                                            size: 10,
                                            color: qc.inkMuted,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    units[i].title.of(lang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      letterSpacing: -0.45,
                                      fontWeight: FontWeight.w700,
                                      color: unlocked(i)
                                          ? qc.ink
                                          : qc.inkSubtle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
    );
  }
}
