import 'data/history_topics.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/publications.dart';
import '../data/repository.dart';
import '../data/i18n.dart';
import '../theme/qadam_theme.dart';

class AdminWeb extends StatelessWidget {
  const AdminWeb({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Qadam Studio',
    debugShowCheckedModeBanner: false,
    theme: buildQadamTheme(Brightness.light),
    home: const _Studio(),
  );
}

class _Studio extends StatefulWidget {
  const _Studio();
  @override
  State<_Studio> createState() => _StudioState();
}

class _StudioState extends State<_Studio> {
  bool busy = true;
  String? error;
  final message = TextEditingController();
  int tab = 0;
  late ContentBundle base, catalog;
  Json entries = {};
  List<Json> students = [];
  String query = '';
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!await Publications.authorized()) {
        error = 'Доступ только для редакторов';
        return;
      }
      base = await ContentRepository.load();
      entries = await Publications.read();
      catalog = await Publications.bundle(entries);
      students = await Publications.students();
      message.text = entries['notice']?['text'] ?? '';
    } catch (_) {
      error =
          'Кабинет недоступен. Проверьте подключение, права редактора и миграцию Supabase.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> publish(String id, Json body) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final updated = {...entries, id: body};
      final next = await Publications.bundle(updated);
      await Publications.write(id, body);
      entries = updated;
      catalog = next;
      if (mounted) toast('Опубликовано');
    } on FormatException {
      if (mounted) {
        toast('Оставьте хотя бы один урок и тест по каждому предмету.');
      }
    } catch (_) {
      if (mounted) {
        toast('Изменения не опубликованы. Проверьте связь и доступ.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> editHistory() async {
    final books = await Future.wait([
      historyBook(catalog.lessons, true),
      historyBook(catalog.lessons, false),
    ]);
    if (!mounted) return;
    final topics = (books.last['items'] as List).cast<Json>();
    final selected = await showModalBottomSheet<Json>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .8,
        child: ListView(
          children: [
            const ListTile(title: Text('Темы по истории Казахстана')),
            for (final t in topics)
              ListTile(
                title: Text(t['title']),
                subtitle: Text(t['chapter']),
                trailing: Icon(
                  entries.containsKey(historyMediaId(t['number']))
                      ? Icons.edit_outlined
                      : Icons.add_circle_outline,
                ),
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final id = historyMediaId(selected['number']);
    final kk = (books.first['items'] as List).firstWhere(
      (t) => t['number'] == selected['number'],
    );
    final form = GlobalKey<FormState>();
    final media = <String, dynamic>{};
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(selected['title']),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final lang in ['kk', 'ru']) ...[
                    Text(
                      lang == 'kk' ? kk['title'] : selected['title'],
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue:
                          entries[id]?['media']?[lang]?['video'] ?? '',
                      decoration: InputDecoration(
                        labelText: 'Видео · ${lang.toUpperCase()}',
                        hintText: 'https://example.com/lesson.mp4',
                        helperText:
                            'Прямая HTTPS-ссылка на видео, без страницы плеера',
                        helperMaxLines: 2,
                      ),
                      validator: (v) {
                        final value = v!.trim();
                        if (value.isEmpty) return null;
                        final url = Uri.tryParse(value);
                        if (url == null ||
                            url.scheme != 'https' ||
                            url.host.isEmpty ||
                            url.host == 'youtu.be' ||
                            url.host.endsWith('youtube.com')) {
                          return 'Укажите прямую HTTPS-ссылку на видео';
                        }
                        return null;
                      },
                      onSaved: (v) => media[lang] = {'video': v!.trim()},
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue:
                          entries[id]?['media']?[lang]?['description'] ?? '',
                      minLines: 3,
                      maxLines: 10,
                      decoration: InputDecoration(
                        labelText: 'Описание · ${lang.toUpperCase()}',
                        helperText: 'Пустое поле сохраняет исходный текст темы',
                      ),
                      onSaved: (v) => media[lang]['description'] = v!.trim(),
                    ),
                    ExpansionTile(
                      title: Text('Вопросы теста · ${lang.toUpperCase()}'),
                      children: [
                        for (final q in (lang == 'kk' ? kk : selected)['quiz'])
                          ListTile(
                            title: Text(q['prompt']),
                            subtitle: Text(q['correct']),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                form.currentState!.save();
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Опубликовать'),
          ),
        ],
      ),
    );
    if (save == true && mounted) await publish(id, {'media': media});
  }

  Future<void> editor(CourseSection section, [LessonRef? lesson]) async {
    final id = lesson?.id ?? 'course-${DateTime.now().microsecondsSinceEpoch}';
    final Json draft = {
      'section': section.id,
      'title': {
        'ru': lesson?.title.ru ?? '',
        'kk': lesson?.title.kk ?? '',
        'en': lesson?.title.en ?? '',
      },
      'media': lesson?.media ?? {},
      'questions': lesson == null ? [] : await lesson.rawQuestions(),
    };
    if (lesson != null) {
      final source = await lesson.load();
      draft['media'] = {
        for (final lang in ['ru', 'kk', 'en'])
          lang: {
            ...?lesson.media[lang] as Map?,
            if ((lesson.media[lang]?['description'] ?? '') == '')
              'description': source.notes(lang).join('\n\n'),
          },
      };
    }
    if (!mounted) return;
    final result = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) => _Editor(
          id: id,
          subject: section.subject,
          draft: jsonDecode(jsonEncode(draft)),
        ),
      ),
    );
    if (result != null && mounted) await publish(id, result);
  }

  Future<void> hide(CourseSection s, LessonRef lesson) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Снять с публикации?'),
        content: Text(lesson.title.ru),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Скрыть'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await publish(lesson.id, {
      'section': s.id,
      'hidden': true,
      'title': {'ru': lesson.title.ru},
      'restore': entries[lesson.id],
    });
  }

  Widget panel(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
  Widget title(String text) => Text(
    text,
    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  );
  List<Widget> content() {
    switch (tab) {
      case 0:
        return [
          Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: const Color(0xff083f39),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Wrap(
              spacing: 32,
              runSpacing: 18,
              children: [
                for (final pair in [
                  ('Ученики', students.length),
                  ('Уроки', catalog.lessons.length),
                  ('Вопросы', catalog.byQuestion.length),
                  (
                    'Начали курс',
                    students.where((s) => (s['completed'] ?? 0) > 0).length,
                  ),
                ])
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${pair.$2}',
                        style: const TextStyle(
                          color: Color(0xffd6fa93),
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        pair.$1,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          panel([
            title('Содержание курса'),
            const SizedBox(height: 12),
            for (final s in catalog.subjects)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.title.ru),
                subtitle: Text(
                  'Уроков — ${catalog.lessons.where((l) => l.subject == s.id).length}',
                ),
                trailing: Text('${catalog.subjectIds(s.id).length} вопр.'),
                onTap: () => setState(() => tab = 1),
              ),
          ]),
          panel([
            title('Объявление на главной'),
            const SizedBox(height: 12),
            TextField(
              controller: message,
              maxLength: 300,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Что сообщить ученикам?',
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () =>
                      publish('notice', {'text': message.text.trim()}),
                  child: const Text('Опубликовать'),
                ),
                TextButton(
                  onPressed: () {
                    message.clear();
                    publish('notice', {'text': ''});
                  },
                  child: const Text('Снять с публикации'),
                ),
              ],
            ),
          ]),
          const Text(
            'Количество загрузок недоступно до подключения статистики магазинов.',
          ),
        ];
      case 1:
        return [
          panel([
            ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: const Text('Темы по истории Казахстана'),
              subtitle: const Text(
                'Видео, описание и вопросы теста · ҚАЗ / РУС',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: busy ? null : editHistory,
            ),
          ]),
          for (final section in base.sections)
            panel([
              Text(
                AppCopy.subjectFull('ru', section.subject),
                style: TextStyle(
                  color: context.qc.accentInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              title(section.title.ru),
              const SizedBox(height: 12),
              for (final lesson
                  in catalog.sections
                      .where((s) => s.id == section.id)
                      .expand((s) => s.lessons))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(lesson.title.ru),
                  subtitle: Text('Вопросов — ${lesson.ids.length}'),
                  onTap: () => editor(section, lesson),
                  trailing: IconButton(
                    tooltip: 'Скрыть урок',
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () => hide(section, lesson),
                  ),
                ),
              for (final e in entries.entries.where(
                (e) =>
                    e.value['section'] == section.id &&
                    e.value['hidden'] == true,
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(e.value['title']['ru']),
                  subtitle: const Text('Скрыт'),
                  trailing: TextButton(
                    onPressed: () async {
                      final original = section.lessons
                          .where((l) => l.id == e.key)
                          .firstOrNull;
                      await publish(
                        e.key,
                        e.value['restore'] ??
                            {
                              'section': section.id,
                              'title': {
                                'ru': original!.title.ru,
                                'kk': original.title.kk,
                                'en': original.title.en,
                              },
                              'media': original.media,
                              'questions': await original.rawQuestions(),
                            },
                      );
                    },
                    child: const Text('Вернуть'),
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => editor(section),
                  icon: const Icon(Icons.add),
                  label: const Text('Урок и тест'),
                ),
              ),
            ]),
        ];
      default:
        return [
          panel([
            title('Ученики · ${students.length}'),
            const SizedBox(height: 15),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Имя, телефон, город или класс',
                border: OutlineInputBorder(),
              ),
              onChanged: (s) => setState(() => query = s.toLowerCase().trim()),
            ),
            const SizedBox(height: 15),
            if (students.isEmpty)
              const Text(
                'Зарегистрированных учеников пока нет. Демоанкеты не сохраняются.',
              ),
            for (final s in students.where(
              (s) => s.values.join(' ').toLowerCase().contains(query),
            ))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s['name'] ?? '—'),
                subtitle: Text(
                  "${s['phone']} · ${s['city']} · ${s['grade']} кл.\nУроков пройдено — ${s['completed']}",
                ),
              ),
          ]),
        ];
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Qadam Studio',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(
          tooltip: 'Обновить',
          onPressed: busy ? null : load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: busy
            ? const Center(child: CircularProgressIndicator())
            : error != null
            ? Center(child: Text(error!))
            : ListView(
                key: ValueKey(tab),
                padding: const EdgeInsets.all(18),
                children: [
                  if (Publications.local)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 15),
                      child: Text(
                        'Локальное демо · Изменения видны только в этом браузере',
                      ),
                    ),
                  ...content(),
                ],
              ),
      ),
    ),
    bottomNavigationBar: error != null
        ? null
        : NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                label: 'Обзор',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book),
                label: 'Каталог',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                label: 'Ученики',
              ),
            ],
          ),
  );
}

class _Editor extends StatefulWidget {
  const _Editor({required this.id, required this.subject, required this.draft});
  final String id, subject;
  final Json draft;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  String lang = 'ru';
  Json get d => widget.draft;
  List get questions => d['questions'];
  final form = GlobalKey<FormState>();
  void add() => setState(
    () => questions.add({
      'id': '${widget.id}-${DateTime.now().microsecondsSinceEpoch}',
      'subject': widget.subject,
      'prompt': <String, dynamic>{},
      'options': List.generate(4, (_) => <String, dynamic>{}),
      'correctIndex': 0,
      'explanation': <String, dynamic>{},
    }),
  );
  Widget field(
    String label,
    Map map,
    String key, {
    int lines = 1,
    bool required = false,
    bool url = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      key: ValueKey((map, key)),
      initialValue: map[key] ?? '',
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      onChanged: (s) => map[key] = s.trim(),
      validator: (s) {
        final v = s?.trim() ?? '';
        if (required &&
            v.isEmpty &&
            !map.values.any((v) => v is String && v.trim().isNotEmpty)) {
          return 'Заполните поле';
        }
        if (url && v.isNotEmpty) {
          final uri = Uri.tryParse(v);
          if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
            return 'Нужен HTTPS-адрес видео';
          }
        }
        return null;
      },
    ),
  );
  void publish() {
    if (!form.currentState!.validate()) return;
    void fail(String text) => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text)));
    if (questions.isEmpty) {
      fail('Добавьте вопрос к уроку');
      return;
    }
    final Json copy = jsonDecode(jsonEncode(d));
    void translate(Map m) {
      final first = [
        lang,
        'kk',
        'ru',
        'en',
      ].map((k) => m[k] ?? '').firstWhere((s) => s != '', orElse: () => '');
      for (final l in ['ru', 'kk', 'en']) {
        if ((m[l] ?? '') == '') m[l] = first;
      }
    }

    translate(copy['title']);
    if (copy['title']['ru'] == '') {
      fail('Добавьте название урока');
      return;
    }
    final Map media = copy['media'];
    for (final m in media.values) {
      final url = m['video'] ?? '';
      if (url != '' &&
          (Uri.tryParse(url)?.scheme != 'https' ||
              Uri.parse(url).host.isEmpty)) {
        fail('Проверьте ссылку во всех переводах');
        return;
      }
    }
    if (widget.id.startsWith('course-') &&
        !media.values.any((m) => (m['description'] ?? '') != '')) {
      fail('Добавьте конспект нового урока');
      return;
    }
    final fallback = media.values
        .where((m) => (m['description'] ?? '') != '')
        .firstOrNull;
    if (fallback != null) {
      for (final l in ['ru', 'kk', 'en']) {
        if ((media[l]?['description'] ?? '') == '') {
          media[l] = {
            ...fallback,
            ...?media[l],
            'description': fallback['description'],
          };
        }
      }
    }
    for (final q in copy['questions']) {
      for (final m in [q['prompt'], q['explanation'], ...q['options']]) {
        translate(m);
      }
      for (final l in ['ru', 'kk', 'en']) {
        final options = [
          for (final m in q['options']) m[l].toString().trim().toLowerCase(),
        ];
        if (options.contains('') ||
            options.toSet().length != options.length ||
            q['prompt'][l] == '') {
          fail('Проверьте вопрос и варианты ответа во всех переводах');
          return;
        }
      }
    }
    Navigator.pop(context, copy);
  }

  @override
  Widget build(BuildContext context) {
    final media = d['media'][lang] ??= <String, dynamic>{};
    return Scaffold(
      appBar: AppBar(title: const Text('Урок и тест')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'kk', label: Text('Қазақша')),
                      ButtonSegment(value: 'ru', label: Text('Русский')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {lang},
                    onSelectionChanged: (v) => setState(() => lang = v.first),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Для новых полей без перевода используется заполненная версия. Перед публикацией сверьте вопросы с материалом.',
                    ),
                  ),
                  field('Название', d['title'], lang, required: true),
                  field('Ссылка на видео · HTTPS', media, 'video', url: true),
                  field('Конспект', media, 'description', lines: 4),
                  for (final (i, q) in questions.indexed)
                    Container(
                      key: ValueKey(q['id']),
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Вопрос ${i + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Убрать вопрос',
                                onPressed: () =>
                                    setState(() => questions.removeAt(i)),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (q['context'] != null)
                            field(
                              'Текст для чтения',
                              q['context']['body'],
                              lang,
                              lines: 4,
                            ),
                          field(
                            'Задание',
                            q['prompt'],
                            lang,
                            lines: 2,
                            required: true,
                          ),
                          for (int j = 0; j < q['options'].length; j++)
                            field(
                              'Ответ ${j + 1}',
                              q['options'][j],
                              lang,
                              required: true,
                            ),
                          DropdownButtonFormField<int>(
                            initialValue: q['correctIndex'],
                            decoration: const InputDecoration(
                              labelText: 'Правильный ответ',
                            ),
                            items: [
                              for (int j = 0; j < q['options'].length; j++)
                                DropdownMenuItem(
                                  value: j,
                                  child: Text('Вариант ${j + 1}'),
                                ),
                            ],
                            onChanged: (v) => q['correctIndex'] = v,
                          ),
                          const SizedBox(height: 15),
                          field('Объяснение', q['explanation'], lang, lines: 2),
                        ],
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: add,
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить вопрос'),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: publish,
                    child: const Text('Опубликовать урок и тест'),
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
