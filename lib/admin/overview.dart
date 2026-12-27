import 'package:flutter/material.dart';
import '../data/repository.dart';
import '../data/publications.dart';
import 'studio_shell.dart';

class Overview extends StatelessWidget {
  const Overview({
    super.key,
    required this.catalog,
    required this.students,
    required this.message,
    required this.open,
    required this.announce,
  });
  final ContentBundle catalog;
  final List<Json> students;
  final TextEditingController message;
  final ValueChanged<String> open, announce;

  @override
  Widget build(BuildContext context) {
    final subjects = StudioPanel(
      children: [
        const Text('Материалы курса', style: heading),
        const SizedBox(height: 10),
        for (final (i, s) in catalog.subjects.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Color(0xffe4ebe8)),
          Builder(
            builder: (context) {
              final (color, icon) = switch (s.id) {
                'history' => (
                  const Color(0xffbf5224),
                  Icons.account_balance_rounded,
                ),
                'math' => (const Color(0xff275cbc), Icons.calculate_rounded),
                _ => (const Color(0xff087561), Icons.auto_stories_rounded),
              };
              final lessons = catalog.lessons
                  .where((l) => l.subject == s.id)
                  .length;
              final count = catalog.subjectIds(s.id).length;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: .1),
                  child: Icon(icon, color: color),
                ),
                title: Text(
                  s.title.ru,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Уроков в каталоге — $lessons\nВопросов в уроках — $count',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => open(s.id),
              );
            },
          ),
        ],
        const Divider(),
        Text(
          'Отдельно по истории — ${catalog.historyCases.length} материалов с заданиями по тексту.',
          style: const TextStyle(color: muted),
        ),
      ],
    );
    final notice = StudioPanel(
      children: [
        const Text('Объявление на главной', style: heading),
        const SizedBox(height: 16),
        TextField(
          controller: message,
          maxLength: 300,
          minLines: 4,
          maxLines: 7,
          decoration: const InputDecoration(hintText: 'Что сообщить ученикам?'),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.icon(
              onPressed: () => announce(message.text.trim()),
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Опубликовать'),
            ),
            TextButton(
              onPressed: () {
                message.clear();
                announce('');
              },
              child: const Text('Снять с публикации'),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, size) => ListView(
        children: [
          if (size.maxWidth >= 810)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: subjects),
                const SizedBox(width: 18),
                Expanded(flex: 5, child: notice),
              ],
            )
          else ...[
            subjects,
            notice,
          ],
          Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Text(
              'Учеников — ${students.length}     Начали курс — ${students.where((s) => (s['completed'] ?? 0) > 0).length}',
              style: const TextStyle(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
