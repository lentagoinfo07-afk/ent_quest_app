import 'workspace.dart';
import 'package:flutter/material.dart';
import '../data/publications.dart';
import '../data/repository.dart';
import 'studio_shell.dart';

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
  Future<void> create() async {
    final sections = widget.base.forSubject(subject).toList();
    final choice = await showModalBottomSheet<CourseSection>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .76,
        child: Column(
          children: [
            const Text(
              'В какой раздел добавить урок?',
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
                      title: Text(s.title.ru, style: strong),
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
    if (mounted && choice != null) widget.edit(choice);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth < 670;
      final subjects = widget.base.subjects.toList();
      final visible = {
        for (final s in widget.catalog.forSubject(subject)) s.id: s.lessons,
      };
      final panels = <Widget>[];
      const filters = ['Все уроки', 'С видео', 'Без видео', 'Скрытые'];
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
                                  'РАЗДЕЛ ${(index + 1).toString().padLeft(2, "0")}',
                                  style: caption.copyWith(
                                    fontSize: 11,
                                    letterSpacing: 1.2,
                                    color: pine,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  section.title.ru,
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
                    tooltip: 'Добавить урок',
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
                                Text(l.title.ru, style: strong),
                                if (narrow)
                                  Text(
                                    'Вопросов · ${l.ids.length}   •   ${video(l) ? "С видео" : "Без видео"}',
                                    style: caption,
                                  ),
                              ],
                            ),
                          ),
                          if (!narrow) ...[
                            SizedBox(
                              width: 118,
                              child: Text(
                                'Вопросов · ${l.ids.length}',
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
                                    video(l) ? 'С видео' : 'Без видео',
                                    style: caption,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          IconButton(
                            tooltip: 'Редактировать урок',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: pine,
                            ),
                            onPressed: () => widget.edit(section, l),
                          ),
                          IconButton(
                            tooltip: 'Скрыть урок',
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
                    title: Text(e.value['title']['ru']),
                    subtitle: const Text('Скрыт'),
                    trailing: TextButton(
                      onPressed: () => widget.restore(section, e),
                      child: const Text('Вернуть'),
                    ),
                  ),
              ],
            ],
          ),
        );
      }
      final add = FilledButton.icon(
        onPressed: create,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Новый урок'),
      );
      final menu = PopupMenuButton<int>(
        tooltip: 'Фильтр уроков',
        initialValue: filter,
        onSelected: (n) => setState(() => filter = n),
        itemBuilder: (_) => [
          for (final (i, label) in filters.indexed)
            PopupMenuItem(value: i, child: Text(label)),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: filter == 0 ? Colors.white : soft,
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
        'Найти раздел или урок',
        (s) => setState(() => query = s),
        key: ValueKey(subject),
      );
      return Column(
        children: [
          Strip(
            [
              for (final s in subjects)
                (
                  s.shortTitle.ru,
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
                          bg: Colors.white,
                        ),
                        title: const Text(
                          'Темы по истории Казахстана',
                          style: strong,
                        ),
                        subtitle: const Text(
                          'Видео, конспекты, тесты и задания ҰБТ',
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
                  const EmptyPanel(
                    Icons.search_off_rounded,
                    'Уроки не найдены',
                    'Выберите другой фильтр или измените запрос.',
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
