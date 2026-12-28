import 'studio_language.dart';
import 'workspace.dart';
import 'package:flutter/material.dart';
import '../data/publications.dart';
import '../data/repository.dart';
import 'studio_shell.dart';

Future<void> createStudioLesson(
  BuildContext context,
  ContentBundle base,
  void Function(CourseSection, [LessonRef?]) edit, {
  String? subject,
}) async {
  final sections = subject == null ? base.sections : base.forSubject(subject);
  final choice = await showModalBottomSheet<CourseSection>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: panel,
    builder: (ctx) => FractionallySizedBox(
      heightFactor: .76,
      child: Column(
        children: [
          Text(
            context.tr(
              'В какой раздел добавить урок?',
              'Сабақты қай бөлімге қосамыз?',
            ),
            style: heading,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              children: [
                for (final (i, s) in sections.indexed)
                  ListTile(
                    leading: Text('${i + 1}'.padLeft(2, '0'), style: caption),
                    subtitle: subject == null
                        ? Text(
                            base.subjects
                                .firstWhere((m) => m.id == s.subject)
                                .title
                                .of(context.studioLang),
                          )
                        : null,
                    title: Text(s.title.of(context.studioLang), style: strong),
                    trailing: const Icon(Icons.add_rounded, color: pine),
                    onTap: () => Navigator.pop(ctx, s),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  if (context.mounted && choice != null) edit(choice);
}

class Catalog extends StatefulWidget {
  const Catalog({
    super.key,
    required this.base,
    required this.catalog,
    required this.entries,
    required this.initialSubject,
    required this.edit,
    required this.hide,
    required this.restore,
    required this.history,
  });
  final ContentBundle base, catalog;
  final Json entries;
  final String? initialSubject;
  final void Function(CourseSection, [LessonRef?]) edit;
  final void Function(CourseSection, LessonRef) hide;
  final void Function(CourseSection, MapEntry<String, dynamic>) restore;
  final VoidCallback history;
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  late String subject = widget.initialSubject ?? widget.base.subjects.first.id;
  String query = '';
  bool match(String title) => title.toLowerCase().contains(query);
  int filter = 0;
  final folded = <String>{};

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < 670;
      final subjects = widget.base.subjects.toList();
      final visible = {
        for (final s in widget.catalog.forSubject(subject)) s.id: s.lessons,
      };
      final panels = <Widget>[];
      final filters = [
        context.tr('Все уроки', 'Барлық сабақ'),
        context.tr('С видео', 'Видеосы бар'),
        context.tr('Без видео', 'Видеосыз'),
        context.tr('Скрытые', 'Жасырылған'),
      ];
      bool video(LessonRef l) => l.media.values.any(
        (m) => (m['video'] ?? '').toString().trim().isNotEmpty,
      );
      for (final (index, section) in widget.base.forSubject(subject).indexed) {
        final all =
            match(section.title.ru) ||
            match(section.title.kk) ||
            match(section.title.en);
        final lessons = (visible[section.id] ?? <LessonRef>[]).indexed.where((
          pair,
        ) {
          final l = pair.$2;
          return (filter == 0 ||
                  filter == 1 && video(l) ||
                  filter == 2 && !video(l)) &&
              (all ||
                  match(l.title.ru) ||
                  match(l.title.kk) ||
                  match(l.title.en));
        }).toList();
        final hidden = widget.entries.entries
            .where(
              (e) =>
                  (filter == 0 || filter == 3) &&
                  e.value['section'] == section.id &&
                  e.value['hidden'] == true &&
                  (all || match(e.value['title'].values.join(' '))),
            )
            .toList();
        if (lessons.isEmpty && hidden.isEmpty && (!all || filter != 0)) {
          continue;
        }
        final closed =
            folded.contains(section.id) && query.isEmpty && filter == 0;
        panels.add(
          StudioPanel(
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: query.isNotEmpty || filter != 0
                          ? null
                          : () => setState(() {
                              if (!folded.remove(section.id)) {
                                folded.add(section.id);
                              }
                            }),
                      child: Row(
                        children: [
                          if (query.isEmpty && filter == 0)
                            Icon(
                              closed
                                  ? Icons.keyboard_arrow_right
                                  : Icons.keyboard_arrow_down,
                              color: pine,
                            ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr(
                                    'РАЗДЕЛ ${(index + 1).toString().padLeft(2, "0")}',
                                    'БӨЛІМ ${(index + 1).toString().padLeft(2, "0")}',
                                  ),
                                  style: caption.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 1.2,
                                    color: pine,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  section.title.of(context.studioLang),
                                  style: heading.copyWith(
                                    fontSize: narrow ? 16 : 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: context.tr('Добавить урок', 'Сабақ қосу'),
                    style: IconButton.styleFrom(
                      backgroundColor: soft,
                      foregroundColor: pine,
                    ),
                    onPressed: () => widget.edit(section),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (!closed) ...[
                const SizedBox(height: 12),
                for (final (i, l) in lessons) ...[
                  const Divider(height: 1, color: line),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => widget.edit(section, l),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        children: [
                          if (!narrow) ...[
                            SizedBox(
                              width: 42,
                              child: Center(
                                child: Text(
                                  '${i + 1}'.padLeft(2, '0'),
                                  style: caption,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.title.of(context.studioLang),
                                  style: strong,
                                ),
                                if (narrow)
                                  Text(
                                    context.tr(
                                      'Вопросов · ${l.ids.length}   •   ${video(l) ? "С видео" : "Без видео"}',
                                      'Сұрақтар · ${l.ids.length}   •   ${video(l) ? "Видеосы бар" : "Видеосыз"}',
                                    ),
                                    style: caption,
                                  ),
                              ],
                            ),
                          ),
                          if (!narrow) ...[
                            SizedBox(
                              width: 118,
                              child: Text(
                                context.tr(
                                  'Вопросов · ${l.ids.length}',
                                  'Сұрақтар · ${l.ids.length}',
                                ),
                                style: caption,
                              ),
                            ),
                            SizedBox(
                              width: 146,
                              child: Row(
                                children: [
                                  Icon(
                                    video(l)
                                        ? Icons.play_circle_outline
                                        : Icons.videocam_off_outlined,
                                    size: 18,
                                    color: video(l) ? pine : muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    video(l)
                                        ? context.tr('С видео', 'Видеосы бар')
                                        : context.tr('Без видео', 'Видеосыз'),
                                    style: caption,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          IconButton(
                            tooltip: context.tr(
                              'Редактировать урок',
                              'Сабақты өңдеу',
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: pine,
                            ),
                            onPressed: () => widget.edit(section, l),
                          ),
                          IconButton(
                            tooltip: context.tr(
                              'Скрыть урок',
                              'Сабақты жасыру',
                            ),
                            icon: const Icon(
                              Icons.visibility_off_outlined,
                              size: 18,
                              color: muted,
                            ),
                            onPressed: () => widget.hide(section, l),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                for (final e in hidden)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      e.value['title'][context.studioLang] ??
                          e.value['title']['ru'],
                    ),
                    subtitle: Text(context.tr('Скрыт', 'Жасырылған')),
                    trailing: TextButton(
                      onPressed: () => widget.restore(section, e),
                      child: Text(context.tr('Вернуть', 'Қайтару')),
                    ),
                  ),
              ],
            ],
          ),
        );
      }
      final add = FilledButton.icon(
        onPressed: () => createStudioLesson(
          context,
          widget.base,
          widget.edit,
          subject: subject,
        ),
        icon: const Icon(Icons.add, size: 20),
        label: Text(context.tr('Новый урок', 'Жаңа сабақ')),
      );
      final menu = PopupMenuButton<int>(
        tooltip: context.tr('Фильтр уроков', 'Сабақ сүзгісі'),
        initialValue: filter,
        onSelected: (n) => setState(() => filter = n),
        itemBuilder: (_) => [
          for (final (i, label) in filters.indexed)
            PopupMenuItem(value: i, child: Text(label)),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: filter == 0 ? panel : soft,
            border: Border.all(color: line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune, size: 18, color: pine),
              const SizedBox(width: 6),
              Text(filters[filter], style: caption),
            ],
          ),
        ),
      );
      final search = Finder(
        context.tr('Найти раздел или урок', 'Бөлім немесе сабақ іздеу'),
        (s) => setState(() => query = s),
        key: ValueKey(subject),
      );
      return Column(
        children: [
          Strip(
            [
              for (final s in subjects)
                (
                  s.shortTitle.of(context.studioLang),
                  subjectIcon(s.id),
                  widget.catalog
                      .forSubject(s.id)
                      .fold<int>(0, (n, s) => n + s.lessons.length),
                ),
            ],
            subjects.indexWhere((s) => s.id == subject),
            (i) => setState(() {
              subject = subjects[i].id;
              query = '';
              filter = 0;
            }),
          ),
          const SizedBox(height: 14),
          if (narrow) ...[search, const SizedBox(height: 8)],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!narrow) ...[
                Expanded(child: search),
                const SizedBox(width: 12),
              ],
              menu,
              if (!narrow) const SizedBox(width: 12),
              Flexible(
                flex: narrow ? 1 : 0,
                child: FittedBox(child: add),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              key: ValueKey((subject, query, filter)),
              children: [
                if (subject == 'history' && query.isEmpty && filter == 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Material(
                      color: soft,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        leading: const BadgeIcon(
                          Icons.video_library_outlined,
                          bg: panel,
                        ),
                        title: Text(
                          context.tr(
                            'Темы по истории Казахстана',
                            'Қазақстан тарихы тақырыптары',
                          ),
                          style: strong,
                        ),
                        subtitle: Text(
                          context.tr(
                            'Видео, конспекты, тесты и задания ҰБТ',
                            'Видео, конспект, тест және ҰБТ тапсырмалары',
                          ),
                          style: caption,
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_rounded,
                          color: pine,
                        ),
                        onTap: widget.history,
                      ),
                    ),
                  ),
                if (panels.isEmpty)
                  EmptyPanel(
                    Icons.search_off_rounded,
                    context.tr('Уроки не найдены', 'Сабақтар табылмады'),
                    context.tr(
                      'Выберите другой фильтр или измените запрос.',
                      'Басқа сүзгі таңдаңыз немесе сұрауды өзгертіңіз.',
                    ),
                  ),
                ...panels,
              ],
            ),
          ),
        ],
      );
    },
  );
}
