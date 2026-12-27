import 'dart:convert';
import 'studio_shell.dart';
import 'workspace.dart';
import 'package:flutter/material.dart';
import '../data/publications.dart';

class LessonEditor extends StatefulWidget {
  const LessonEditor({
    super.key,
    required this.id,
    required this.subject,
    required this.draft,
  });
  final String id, subject;
  final Json draft;
  @override
  State<LessonEditor> createState() => _LessonEditorState();
}

class _LessonEditorState extends State<LessonEditor> {
  String lang = 'ru';
  Json get d => widget.draft;
  List get questions => d['questions'];
  final form = GlobalKey<FormState>();
  final anchors = <String, GlobalKey>{};
  GlobalKey anchor(String id) => anchors.putIfAbsent(id, () => GlobalKey());
  void jump(String id) {
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = anchor(id).currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 270),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void add() {
    setState(
      () => questions.add({
        'id': '${widget.id}-${DateTime.now().microsecondsSinceEpoch}',
        'subject': widget.subject,
        if (widget.subject == 'reading')
          'context': {
            'title': <String, dynamic>{},
            'body': <String, dynamic>{},
          },
        if (widget.subject == 'math') ...{'_level': 'A', '_domain': '1'},
        'prompt': <String, dynamic>{},
        'options': List.generate(4, (_) => <String, dynamic>{}),
        'correctIndex': 0,
        'explanation': <String, dynamic>{},
      }),
    );
    jump(questions.last['id']);
  }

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
      maxLines: lines == 1 && !label.startsWith('Ответ') ? 1 : null,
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
  int get readingGroup => (d['passages'] as List?)?.firstOrNull ?? 0;
  bool startsText(int i) =>
      readingGroup == 0 || i == 0 || (readingGroup == 2 && i == 2);
  Widget selectValue(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String> change,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) setState(() => change(v));
      },
    ),
  );
  bool get passage => widget.id.startsWith('history-case-');
  bool get topic => widget.id.startsWith('history-media-');
  Future<void> publish() async {
    final errors = form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      Scrollable.ensureVisible(errors.first.context, alignment: .35);
      return;
    }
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

    if (passage) {
      translate(copy['passage']);
      if (copy['passage']['ru'] == '') {
        fail('Добавьте текст для заданий');
        return;
      }
    }
    final List rows = copy['questions'];
    if (widget.subject == 'math') {
      copy['levels'] = rows.map((q) => q['_level'] ?? 'A').join();
      copy['domains'] = rows.map((q) => q['_domain'] ?? '1').join();
    }
    if (widget.subject == 'reading') {
      if (readingGroup != 0 && rows.length != 5) {
        fail('Для блока ҰБТ нужно ровно пять вопросов');
        return;
      }
      for (final (i, q) in rows.indexed) {
        if (!startsText(i)) q['context'] = rows[i - 1]['context'];
        final text = q['context'];
        if (text == null) {
          if (readingGroup != 0) {
            fail('Добавьте текст для чтения');
            return;
          }
          continue;
        }
        translate(text['title']);
        translate(text['body']);
        if (text['body']['ru'] == '') {
          fail('Заполните текст для чтения');
          return;
        }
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Проверка публикации'),
        content: SizedBox(
          width: 540,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy['title'][lang],
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                if (passage)
                  const Text('Изменения появятся в уроке и пробном ҰБТ.'),
                if (topic) const Text('Эти вопросы относятся только к уроку.'),
                if ((media[lang]?['video'] ?? '') != '')
                  SelectableText(media[lang]['video']),
                Text(
                  passage
                      ? copy['passage'][lang]
                      : media[lang]?['description'] ?? '',
                ),
                for (final (i, q) in (copy['questions'] as List).indexed) ...[
                  const Divider(height: 28),
                  Text(
                    '${i + 1}. ${q['prompt'][lang]}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (q['context'] != null)
                    Text(q['context']['body'][lang] ?? ''),
                  for (final (j, o) in (q['options'] as List).indexed)
                    Text(
                      '${j == q['correctIndex'] ? "✓" : "•"} ${o[lang]}',
                      style: TextStyle(
                        color: j == q['correctIndex']
                            ? Colors.green.shade800
                            : null,
                      ),
                    ),
                  Text(q['explanation'][lang] ?? ''),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('К правкам'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Опубликовать'),
          ),
        ],
      ),
    );
    if (mounted && ok == true) Navigator.pop(context, copy);
  }

  @override
  Widget build(BuildContext context) {
    final media = d['media'][lang] ??= <String, dynamic>{};
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final subjectName = switch (widget.subject) {
      'math' => 'Математика',
      'reading' => 'Чтение',
      _ => 'История',
    };
    return Scaffold(
      backgroundColor: const Color(0xfff5f7f5),
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: ink,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            passage
                ? 'Задания ҰБТ'
                : wide
                ? '$subjectName  /  Редактор урока'
                : subjectName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          if (wide)
            TextButton.icon(
              onPressed: () =>
                  Navigator.pop<Json>(context, {...d, '_draft': true}),
              icon: const Icon(Icons.save_outlined),
              label: const Text('В черновики'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            )
          else
            IconButton(
              tooltip: 'Сохранить черновик на устройстве',
              icon: const Icon(Icons.save_outlined),
              onPressed: () =>
                  Navigator.pop<Json>(context, {...d, '_draft': true}),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FilledButton(
              onPressed: publish,
              style: FilledButton.styleFrom(
                backgroundColor: lime,
                foregroundColor: ink,
                minimumSize: const Size(44, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: const Text('Проверить'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: Colors.white,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton.icon(
                              onPressed: () => jump('content'),
                              icon: const Icon(
                                Icons.article_outlined,
                                size: 18,
                              ),
                              label: Text(passage ? 'Текст' : 'Материал'),
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Перейти к вопросу',
                        enabled: questions.isNotEmpty,
                        onSelected: jump,
                        itemBuilder: (_) => [
                          for (final (i, q) in questions.indexed)
                            PopupMenuItem(
                              value: q['id'],
                              child: Text(
                                "${i + 1}. ${q['prompt'][lang] ?? ''}",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            children: [
                              Text(
                                'Вопросы · ${questions.length}',
                                style: strong,
                              ),
                              const Icon(Icons.expand_more, color: pine),
                            ],
                          ),
                        ),
                      ),
                      if (!passage)
                        IconButton(
                          tooltip: 'Добавить вопрос',
                          onPressed: add,
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: pine,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KeyedSubtree(
                          key: anchor('content'),
                          child: StudioPanel(
                            children: [
                              Row(
                                children: [
                                  BadgeIcon(subjectIcon(widget.subject)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      passage
                                          ? 'Текст для заданий'
                                          : 'Материалы урока',
                                      style: heading,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              SegmentedButton<String>(
                                showSelectedIcon: false,
                                style: SegmentedButton.styleFrom(
                                  selectedBackgroundColor: soft,
                                  selectedForegroundColor: pine,
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(color: line),
                                ),
                                segments: [
                                  ButtonSegment(
                                    value: 'kk',
                                    label: Text('Қазақша'),
                                  ),
                                  ButtonSegment(
                                    value: 'ru',
                                    label: Text('Русский'),
                                  ),
                                  if (!topic)
                                    ButtonSegment(
                                      value: 'en',
                                      label: Text('English'),
                                    ),
                                ],
                                selected: {lang},
                                onSelectionChanged: (v) =>
                                    setState(() => lang = v.first),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  'Если перевод отсутствует, ученики увидят заполненную версию.',
                                  style: caption,
                                ),
                              ),
                              field(
                                'Название',
                                d['title'],
                                lang,
                                required: true,
                              ),
                              if (passage)
                                field(
                                  'Общий текст',
                                  d['passage'],
                                  lang,
                                  lines: 5,
                                  required: true,
                                )
                              else ...[
                                field(
                                  'Ссылка на видео · HTTPS',
                                  media,
                                  'video',
                                  url: true,
                                ),
                                field(
                                  'Конспект',
                                  media,
                                  'description',
                                  lines: 4,
                                ),
                              ],
                              if (widget.subject == 'reading')
                                selectValue(
                                  'Формат заданий',
                                  readingGroup.toString(),
                                  const {
                                    '0': 'Тренировка',
                                    '2': 'ҰБТ · два текста (2 + 3)',
                                    '5': 'ҰБТ · один текст (5)',
                                  },
                                  (v) => d['passages'] = v == '2'
                                      ? [2, 3]
                                      : v == '5'
                                      ? [5]
                                      : [],
                                ),
                              if (readingGroup != 0)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 14),
                                  child: Text(
                                    'При публикации текст первого вопроса заменит текст всего блока. В формате 2 + 3 второй блок начинается с вопроса 3.',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        for (final (i, q) in questions.indexed)
                          Container(
                            key: anchor(q['id']),
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: line),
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
                                    if (!passage)
                                      IconButton(
                                        tooltip: 'Дублировать вопрос',
                                        icon: const Icon(Icons.copy_outlined),
                                        onPressed: () => setState(() {
                                          final Json clone = jsonDecode(
                                            jsonEncode(q),
                                          );
                                          clone['id'] =
                                              '${widget.id}-${DateTime.now().microsecondsSinceEpoch}';
                                          questions.insert(i + 1, clone);
                                          jump(clone['id']);
                                        }),
                                      ),
                                    if (!passage)
                                      IconButton(
                                        tooltip: 'Убрать вопрос',
                                        onPressed: () => setState(
                                          () => questions.removeAt(i),
                                        ),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (widget.subject == 'math') ...[
                                  selectValue(
                                    'Сложность ҰБТ',
                                    q['_level'] ?? 'A',
                                    const {
                                      'A': 'A · Базовый',
                                      'B': 'B · Средний',
                                      'C': 'C · Высокий',
                                    },
                                    (v) => q['_level'] = v,
                                  ),
                                  selectValue(
                                    'Раздел ҰБТ',
                                    q['_domain'] ?? '1',
                                    const {
                                      '1': 'Числовые рассуждения',
                                      '2': 'Данные и вероятность',
                                      '3': 'Изменения и зависимости',
                                      '4': 'Пространство и форма',
                                    },
                                    (v) => q['_domain'] = v,
                                  ),
                                ],
                                if (q['context'] != null && startsText(i)) ...[
                                  field(
                                    'Заголовок текста',
                                    q['context']['title'],
                                    lang,
                                  ),
                                  field(
                                    'Текст для чтения',
                                    q['context']['body'],
                                    lang,
                                    lines: 4,
                                  ),
                                ],
                                field(
                                  'Задание',
                                  q['prompt'],
                                  lang,
                                  lines: 2,
                                  required: true,
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    'Отметьте правильный ответ слева',
                                    style: caption,
                                  ),
                                ),
                                for (int j = 0; j < q['options'].length; j++)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: IconButton(
                                          tooltip:
                                              'Правильный ответ · ${j + 1}',
                                          onPressed: () => setState(
                                            () => q['correctIndex'] = j,
                                          ),
                                          icon: Icon(
                                            j == q['correctIndex']
                                                ? Icons.check_circle
                                                : Icons.radio_button_unchecked,
                                            color: j == q['correctIndex']
                                                ? pine
                                                : muted,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: field(
                                          'Ответ ${j + 1}',
                                          q['options'][j],
                                          lang,
                                          required: true,
                                          lines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                field(
                                  'Объяснение',
                                  q['explanation'],
                                  lang,
                                  lines: 2,
                                ),
                              ],
                            ),
                          ),
                        if (!passage)
                          OutlinedButton.icon(
                            onPressed: add,
                            icon: const Icon(Icons.add),
                            label: const Text('Добавить вопрос'),
                          ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: publish,
                          child: const Text('Проверить перед публикацией'),
                        ),
                        const SizedBox(height: 26),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
