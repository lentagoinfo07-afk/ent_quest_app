import '../widgets/motion.dart';
import '../widgets/notification_bell.dart';
import '../widgets/motivation_card.dart';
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

  Future<Map<String, dynamic>>? book;
  String? bookLang;
  int? chapterIndex = 0;
  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    if (bookLang != c.lang || book == null) {
      bookLang = c.lang;
      book = loadHistoryBook(c, c.lang == 'kk', () => mounted);
    }
    return FutureBuilder<Map<String, dynamic>>(
      future: book,
      builder: (context, snapshot) {
        if (snapshot.hasError) return _home(context, [], retry: true);
        if (!snapshot.hasData && c.activeSubject == 'history') {
          return const Center(child: CircularProgressIndicator());
        }
        return _home(
          context,
          (snapshot.data?['items'] as List?)?.cast<Map<String, dynamic>>() ??
              [],
        );
      },
    );
  }

  Widget _home(
    BuildContext context,
    List<Map<String, dynamic>> all, {
    bool retry = false,
  }) {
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

    final chapters = id == 'history'
        ? all.map((t) => t['chapter'] as String).toSet().toList()
        : <String>[];
    final chapter = chapterIndex != null && chapterIndex! < chapters.length
        ? chapters[chapterIndex!]
        : null;
    final topics = all.where((t) => t['chapter'] == chapter).toList();
    final history = topics.isNotEmpty;
    bool read(Map<String, dynamic> t) =>
        c.studiedHistory5.contains(t['number']);
    final next = topics.indexWhere((t) => !read(t));
    final currentIndex = history
        ? (next < 0 ? topics.length - 1 : next)
        : units.indexOf(lesson);
    final current = history ? topics[currentIndex] : null;
    final count = current == null
        ? lesson.ids.length
        : (current['quiz'] as List).length;
    final minutes = (count * .6).ceil();
    final length = history ? topics.length : units.length;
    bool done(int i) =>
        history ? read(topics[i]) : c.completedLessons.containsKey(units[i].id);
    bool unlocked(int i) =>
        history ||
        units[i].id.startsWith('$id-topic-') ||
        units[i].id.startsWith('practice-') ||
        i <= currentIndex ||
        done(i);
    int stars(int i) {
      if (!history) return c.completedLessons[units[i].id]?.stars ?? 0;
      final t = topics[i];
      final number = t['number'];
      final n = (t['quiz'] as List).length;
      final correct = List.generate(
        n,
        (j) => c.history5Answers['$number:$j'] == true,
      ).where((v) => v).length;
      return (correct * 3 / n).round();
    }

    void open(int i) {
      if (history) {
        openHistoryTopic(context, c, topics[i]);
      } else {
        openLesson(context, c, units[i]);
      }
    }

    final multiline = history || id != 'history';
    final orange =
        id == 'history' && Theme.of(context).brightness == Brightness.light;
    final color = orange ? qc.accent : qc.subjectColor(id);
    final lip = orange ? qc.accentLip : qc.subjectLip(id);
    final parts = c.unlockedYurtParts;
    final errors = c.mistakes.length;
    void start() => open(currentIndex);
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
        QadamTopBar(
          lang: c.lang,
          streak: c.streak,
          xp: c.xp,
          hearts: c.hearts,
          trailing: NotificationBell(controller: c),
        ),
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
                          final topicTab =
                              chapterIndex != null &&
                              all.isNotEmpty &&
                              subject.id == 'history';
                          final done = topicTab
                              ? all.where(read).length
                              : c.completedLessonsForSubject(subject.id);
                          final total = topicTab
                              ? all.length
                              : bundle.lessons
                                    .where((l) => l.subject == subject.id)
                                    .length;
                          final shade = active
                              ? color
                              : qc.subjectColor(subject.id);
                          final ink = active ? Colors.white : qc.inkMuted;
                          return TactileButton(
                            lipHeight: 0,
                            height: 66,
                            radius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            backgroundColor: active ? shade : qc.surface,
                            lipColor: active ? lip : qc.borderStrong,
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
                                          AppCopy.ptsShort(
                                            lang,
                                            subject.entPoints,
                                          ),
                                          style: monoStyle(
                                            size: 11,
                                            color: ink,
                                          ),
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
              if (retry && id == 'history')
                TextButton.icon(
                  onPressed: () => setState(() => book = null),
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    tr(
                      'Тақырыптарды қайта жүктеу',
                      'Загрузить темы заново',
                      'Reload topics',
                    ),
                  ),
                ),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: Container(
                  key: ValueKey(current?['number'] ?? lesson.id),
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
                                        history
                                            ? currentIndex + 1
                                            : lesson.lessonNumber,
                                      ),
                                    ),
                                    badge(AppCopy.subjectShort(lang, id)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  current?['title'] ?? lesson.title.of(lang),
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
                                !done(currentIndex)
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
              MotivationCard(
                text: c.motivation.text(lang),
                color: color,
                lang: lang,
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
                    const BarysMascot(
                      mood: BarysMood.greeting,
                      interactive: false,
                      size: 44,
                    ),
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
                        key: ValueKey(chapter ?? section.id),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          chapter ?? section.title.of(lang),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: color,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (chapters.isNotEmpty || bundle.forSubject(id).length > 1)
                    TextButton(
                      onPressed: () {
                        final list = bundle.forSubject(id);
                        showModalBottomSheet<void>(
                          context: context,
                          useSafeArea: true,
                          builder: (sheet) => ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            itemCount: chapters.length + list.length,
                            itemBuilder: (_, index) {
                              if (index < chapters.length) {
                                final group = all.where(
                                  (t) => t['chapter'] == chapters[index],
                                );
                                final studied = group.where(read).length;
                                final total = group.length;
                                return ListTile(
                                  selected: chapter == chapters[index],
                                  leading: Icon(
                                    studied == total
                                        ? Icons.check_circle
                                        : Icons.menu_book_outlined,
                                  ),
                                  title: Text(chapters[index]),
                                  trailing: Text('$studied/$total'),
                                  onTap: () {
                                    setState(() => chapterIndex = index);
                                    Navigator.pop(sheet);
                                  },
                                );
                              }
                              final item = list[index - chapters.length];
                              final done = item.lessons
                                  .where(
                                    (l) => c.completedLessons.containsKey(l.id),
                                  )
                                  .length;
                              return ListTile(
                                selected: !history && item == section,
                                leading: Icon(
                                  c.complete(item)
                                      ? Icons.check_circle
                                      : Icons.menu_book_outlined,
                                ),
                                title: Text(item.title.of(lang)),
                                trailing: Text('$done/${item.lessons.length}'),
                                onTap: () {
                                  if (id == 'history') {
                                    setState(() => chapterIndex = null);
                                  }
                                  c.selectSection(item);
                                  Navigator.pop(sheet);
                                },
                              );
                            },
                          ),
                        );
                      },
                      child: Text(
                        tr('Бөлімдер', 'Все разделы', 'All sections'),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < length; i++)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (i < length - 1)
                      Positioned(
                        left: 0,
                        top: 30,
                        width: 75,
                        height: multiline ? 94 : 76,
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
                              key: ValueKey(
                                history ? topics[i]['number'] : units[i].id,
                              ),
                              open: unlocked(i),
                              done: done(i),
                            ),
                            onTap: unlocked(i) ? () => open(i) : null,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: TactileButton(
                              lipHeight: 0,
                              height: multiline ? 80 : 62,
                              radius: 18,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              onPressed: unlocked(i) ? () => open(i) : null,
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
                                        StarsRow(stars: stars(i))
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
                                    history
                                        ? topics[i]['title']
                                        : units[i].title.of(lang),
                                    maxLines: multiline ? 2 : 1,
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
              if (history ? next < 0 : c.complete(section))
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
