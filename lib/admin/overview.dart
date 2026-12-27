import 'package:flutter/material.dart';
import '../data/repository.dart';
import '../data/publications.dart';
import 'studio_shell.dart';
import 'charts.dart';
import 'landscape.dart';

class Overview extends StatelessWidget {
  const Overview({
    super.key,
    required this.catalog,
    required this.students,
    required this.message,
    required this.open,
    required this.announce,
    this.refresh,
    this.viewStudents,
    this.published = '',
  });
  final ContentBundle catalog;
  final List<Json> students;
  final TextEditingController message;
  final ValueChanged<String> open, announce;
  final VoidCallback? refresh, viewStudents;
  final String published;

  Future<void> editNotice(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Объявление на главной', style: heading),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: TextField(
              autofocus: true,
              controller: message,
              maxLength: 300,
              minLines: 4,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'Что сообщить ученикам?',
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ),
        actions: [
          if (published.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: const Text(
                'Снять с публикации',
                style: TextStyle(color: Colors.red),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          ValueListenableBuilder(
            valueListenable: message,
            builder: (context, value, _) => FilledButton(
              onPressed: value.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(ctx, value.text.trim()),
              child: const Text('Опубликовать'),
            ),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (result == null) {
      message.text = published;
      return;
    }
    message.text = result;
    announce(result);
  }

  @override
  Widget build(BuildContext context) {
    final subjects = subjectStats(catalog);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final started = students.where((s) => (s['completed'] ?? 0) > 0).length;
    final completed = students.fold<int>(
      0,
      (total, s) => total + (s['completed'] as num? ?? 0).toInt(),
    );
    final table = Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Предметы', style: chartTitle),
          const SizedBox(height: 10),
          for (final (i, s) in subjects.indexed) ...[
            if (i > 0) const Divider(height: 1, color: line),
            InkWell(
              onTap: () => open(s.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    Container(
                      width: 39,
                      height: 39,
                      decoration: BoxDecoration(
                        color: s.color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        s.icon,
                        color: Color.lerp(s.color, ink, .16),
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Уроки · ${number(s.lessons)}     Вопросы · ${number(s.count)}',
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: muted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final people = Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Ученики', style: chartTitle)),
              if (viewStudents != null)
                InkWell(
                  onTap: viewStudents,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Text(
                          'К списку',
                          style: TextStyle(
                            fontSize: 13,
                            color: pine,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: pine,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                number(students.length),
                style: const TextStyle(
                  fontSize: 36,
                  letterSpacing: -1.2,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Всего учеников',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: pine,
            backgroundColor: line,
            value: students.isEmpty ? 0 : started / students.length,
          ),
          const SizedBox(height: 12),
          for (final pair in [
            ('Начали курс', started),
            ('Пройдено уроков', completed),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      pair.$1,
                      style: const TextStyle(fontSize: 13, color: muted),
                    ),
                  ),
                  Text(
                    number(pair.$2),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          if (Publications.local)
            const Text(
              'Демо · Анкеты и прогресс вымышлены.',
              style: TextStyle(fontSize: 12, color: muted),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, size) {
        final multi =
            size.maxWidth >= 810 &&
            MediaQuery.textScalerOf(context).scale(14) < 18;
        final bars = SectionsChart(catalog: catalog, subjects: subjects);
        final ring = Distribution(subjects: subjects, open: open);
        const gap = SizedBox(height: 18);
        Widget columns(Widget left, Widget right) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 58, child: left),
            const SizedBox(width: 18),
            Expanded(flex: 42, child: right),
          ],
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Обзор',
                      style: TextStyle(
                        color: ink,
                        fontSize: wide ? 32 : 25,
                        letterSpacing: -1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (wide) ...[
                    IconButton.outlined(
                      onPressed: refresh,
                      tooltip: 'Обновить',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      style: IconButton.styleFrom(
                        foregroundColor: ink,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  FilledButton.icon(
                    onPressed: () => editNotice(context),
                    icon: const Icon(Icons.campaign_outlined, size: 19),
                    label: const Text('Объявление'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      backgroundColor: pine,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              if (!wide && Publications.local)
                const Text(
                  'Демо · Изменения только в этом браузере',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              gap,
              CourseBanner(
                questions: subjects.fold(0, (n, s) => n + s.count),
                lessons: catalog.lessons.length,
                sections: catalog.sections.length,
              ),
              gap,
              if (published.isNotEmpty) ...[
                Surface(
                  child: InkWell(
                    onTap: () => editNotice(context),
                    child: Row(
                      children: [
                        const Icon(Icons.campaign_outlined, color: pine),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            published,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.edit_outlined, color: muted, size: 20),
                      ],
                    ),
                  ),
                ),
                gap,
              ],
              if (multi) ...[
                columns(bars, ring),
                gap,
                columns(table, people),
              ] else ...[
                ring,
                gap,
                bars,
                gap,
                table,
                gap,
                people,
              ],
            ],
          ),
        );
      },
    );
  }
}
