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
  @override
  Widget build(BuildContext context) {
    final panels = <Widget>[];
    for (final section in widget.base.forSubject(subject)) {
      final all = match(section.title.ru) || match(section.title.kk);
      final lessons = widget.catalog
          .forSubject(subject)
          .where((s) => s.id == section.id)
          .expand((s) => s.lessons)
          .where((l) => all || match(l.title.ru) || match(l.title.kk))
          .toList();
      final hidden = widget.entries.entries
          .where(
            (e) =>
                e.value['section'] == section.id &&
                e.value['hidden'] == true &&
                (all || match(e.value['title']['ru'])),
          )
          .toList();
      if (!all && lessons.isEmpty && hidden.isEmpty) continue;
      panels.add(
        StudioPanel(
          children: [
            Row(
              children: [
                Expanded(child: Text(section.title.ru, style: heading)),
                IconButton(
                  tooltip: 'Добавить урок',
                  onPressed: () => widget.edit(section),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            for (final lesson in lessons)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined, color: muted),
                title: Text(lesson.title.ru),
                subtitle: Text('Вопросов — ${lesson.ids.length}'),
                onTap: () => widget.edit(section, lesson),
                trailing: IconButton(
                  tooltip: 'Скрыть урок',
                  icon: const Icon(Icons.visibility_off_outlined),
                  onPressed: () => widget.hide(section, lesson),
                ),
              ),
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
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final s in widget.base.subjects)
              ChoiceChip(
                selected: subject == s.id,
                showCheckmark: false,
                label: Text(s.shortTitle.ru),
                onSelected: (_) => setState(() {
                  subject = s.id;
                  query = '';
                }),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: ValueKey(subject),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Найти раздел или урок',
          ),
          onChanged: (text) =>
              setState(() => query = text.trim().toLowerCase()),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            key: ValueKey((subject, query)),
            children: [
              if (subject == 'history' && query.isEmpty)
                StudioPanel(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.video_library_outlined),
                      title: const Text('Темы по истории Казахстана'),
                      subtitle: const Text(
                        'Видео, конспекты, тесты и задания ҰБТ',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.history,
                    ),
                  ],
                ),
              if (panels.isEmpty)
                const Text('Уроки не найдены. Попробуйте другое название.'),
              ...panels,
            ],
          ),
        ),
      ],
    );
  }
}
