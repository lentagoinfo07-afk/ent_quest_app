import 'package:flutter/material.dart';
import '../data/publications.dart';
import 'studio_shell.dart';

class Students extends StatefulWidget {
  const Students({super.key, required this.students});
  final List<Json> students;
  @override
  State<Students> createState() => _StudentsState();
}

class _StudentsState extends State<Students> {
  String query = '', filter = 'all';
  bool byLessons = false;
  @override
  Widget build(BuildContext context) {
    final matches =
        widget.students
            .where((s) => s.values.join(' ').toLowerCase().contains(query))
            .where(
              (s) =>
                  filter == 'all' ||
                  ((s['completed'] ?? 0) > 0) == (filter == 'active'),
            )
            .toList()
          ..sort(
            (a, b) => byLessons
                ? (b['completed'] ?? 0).compareTo(a['completed'] ?? 0)
                : (a['name'] ?? '').compareTo(b['name'] ?? ''),
          );
    return Column(
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Имя, телефон, город или класс',
          ),
          onChanged: (s) => setState(() => query = s.toLowerCase().trim()),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final e in const {
              'all': 'Все',
              'active': 'Начали',
              'new': 'Не начали',
            }.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: filter == e.key,
                showCheckmark: false,
                onSelected: (_) => setState(() => filter = e.key),
              ),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text('Найдено — ${matches.length}')),
            TextButton.icon(
              icon: const Icon(Icons.sort),
              label: Text(byLessons ? 'По прогрессу' : 'По имени'),
              onPressed: () => setState(() => byLessons = !byLessons),
            ),
          ],
        ),
        Expanded(
          child: matches.isEmpty
              ? Center(
                  child: Text(
                    widget.students.isEmpty
                        ? (Publications.local
                              ? 'В демо анкеты учеников не сохраняются.'
                              : 'Зарегистрированных учеников пока нет.')
                        : 'Совпадений нет. Измените запрос.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: matches.length,
                  itemBuilder: (context, i) {
                    final s = matches[i];
                    return StudioPanel(
                      children: [
                        Text(s['name'] ?? 'Без имени', style: heading),
                        const SizedBox(height: 6),
                        SelectableText(
                          [
                            s['phone'],
                            s['city'],
                            if (s['grade'] != null) "${s['grade']} кл.",
                          ].whereType<String>().join(' · '),
                        ),
                        Text(
                          "Уроков пройдено — ${s['completed'] ?? 0}",
                          style: const TextStyle(color: muted),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}
