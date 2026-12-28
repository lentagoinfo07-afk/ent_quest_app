import 'question_csv.dart';
import 'csv_stub.dart' if (dart.library.js_interop) 'csv_web.dart';
import 'studio_language.dart';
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

  Future<void> importCsv() async {
    final language = lang;
    final kk = context.studioLang == 'kk';
    try {
      final source = await pickCsv();
      if (source == null || !mounted) return;
      final items = parseQuestions(
        source,
        widget.id,
        widget.subject,
        language,
        kk: kk,
      );
      final n = items.length;
      setState(() => questions.addAll(items));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Добавлено вопросов — $n', '$n сұрақ қосылды'),
          ),
        ),
      );
      jump(items.first['id']);
    } catch (e) {
      if (!mounted) return;
      final message = e is FormatException && e.source == null
          ? e.message
          : context.tr(
              'Проверьте формат CSV и кодировку UTF-8',
              'CSV пішімі мен UTF-8 кодтауын тексеріңіз',
            );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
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
      maxLines:
          lines == 1 && !label.startsWith('Ответ') && !label.endsWith('-жауап')
          ? 1
          : null,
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
          return context.tr('Заполните поле', 'Өрісті толтырыңыз');
        }
        if (url && v.isNotEmpty) {
          final uri = Uri.tryParse(v);
          if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
            return context.tr(
              'Нужен HTTPS-адрес видео',
              'Видеоны HTTPS сілтемесімен қосыңыз',
            );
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
      fail(context.tr('Добавьте вопрос к уроку', 'Сабаққа сұрақ қосыңыз'));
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
        fail(
          context.tr(
            'Добавьте текст для заданий',
            'Тапсырмаларға мәтін қосыңыз',
          ),
        );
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
        fail(
          context.tr(
            'Для блока ҰБТ нужно ровно пять вопросов',
            'ҰБТ бөлігінде дәл бес сұрақ болуы керек',
          ),
        );
        return;
      }
      for (final (i, q) in rows.indexed) {
        if (!startsText(i)) q['context'] = rows[i - 1]['context'];
        final text = q['context'];
        if (text == null) {
          if (readingGroup != 0) {
            fail(
              context.tr(
                'Добавьте текст для чтения',
                'Оқуға арналған мәтін қосыңыз',
              ),
            );
            return;
          }
          continue;
        }
        translate(text['title']);
        translate(text['body']);
        if (text['body']['ru'] == '') {
          fail(
            context.tr(
              'Заполните текст для чтения',
              'Оқуға арналған мәтінді толтырыңыз',
            ),
          );
          return;
        }
      }
    }
    translate(copy['title']);
    if (copy['title']['ru'] == '') {
      fail(context.tr('Добавьте название урока', 'Сабақ атауын енгізіңіз'));
      return;
    }
    final Map media = copy['media'];
    for (final m in media.values) {
      final url = m['video'] ?? '';
      if (url != '' &&
          (Uri.tryParse(url)?.scheme != 'https' ||
              Uri.parse(url).host.isEmpty)) {
        fail(
          context.tr(
            'Проверьте ссылку во всех переводах',
            'Барлық аудармадағы сілтемені тексеріңіз',
          ),
        );
        return;
      }
    }
    if (widget.id.startsWith('course-') &&
        !media.values.any((m) => (m['description'] ?? '') != '')) {
      fail(
        context.tr(
          'Добавьте конспект нового урока',
          'Жаңа сабаққа конспект қосыңыз',
        ),
      );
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
          fail(
            context.tr(
              'Проверьте вопрос и варианты ответа во всех переводах',
              'Барлық аудармадағы сұрақ пен жауап нұсқаларын тексеріңіз',
            ),
          );
          return;
        }
      }
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Проверка публикации', 'Жарияланымды тексеру')),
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
                if (widget.id.startsWith('course-'))
                  Text(
                    context.tr(
                      'При первой публикации название урока увидят все в уведомлениях.',
                      'Алғаш жариялағанда сабақтың атауы барлығына хабарлама болып келеді.',
                    ),
                  ),
                if (passage)
                  Text(
                    context.tr(
                      'Изменения появятся в уроке и пробном ҰБТ.',
                      'Өзгерістер сабақта және сынақ ҰБТ-да көрінеді.',
                    ),
                  ),
                if (topic)
                  Text(
                    context.tr(
                      'Эти вопросы относятся только к уроку.',
                      'Бұл сұрақтар тек сабаққа қатысты.',
                    ),
                  ),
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
            child: Text(context.tr('К правкам', 'Өңдеуге оралу')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Опубликовать', 'Жариялау')),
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
      'reading' => context.tr('Чтение', 'Оқу'),
      _ => context.tr('История', 'Тарих'),
    };
    return Scaffold(
      backgroundColor: baseColor,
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
                ? context.tr('Задания ҰБТ', 'ҰБТ тапсырмалары')
                : wide
                ? context.tr(
                    '$subjectName  /  Редактор урока',
                    '$subjectName  /  Сабақты өңдеу',
                  )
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
              label: Text(context.tr('В черновики', 'Жобаға сақтау')),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            )
          else
            IconButton(
              tooltip: context.tr(
                'Сохранить черновик на устройстве',
                'Жобаны құрылғыда сақтау',
              ),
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
                foregroundColor: baseColor,
                minimumSize: const Size(44, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(context.tr('Проверить', 'Тексеру')),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: panel,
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
                              label: Text(
                                passage
                                    ? context.tr('Текст', 'Мәтін')
                                    : 'Материал',
                              ),
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: context.tr('Перейти к вопросу', 'Сұраққа өту'),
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
                                context.tr(
                                  'Вопросы · ${questions.length}',
                                  'Сұрақтар · ${questions.length}',
                                ),
                                style: strong,
                              ),
                              const Icon(Icons.expand_more, color: pine),
                            ],
                          ),
                        ),
                      ),
                      if (!passage)
                        IconButton(
                          tooltip: context.tr('Добавить вопрос', 'Сұрақ қосу'),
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
                                          ? context.tr(
                                              'Текст для заданий',
                                              'Тапсырма мәтіні',
                                            )
                                          : context.tr(
                                              'Материалы урока',
                                              'Сабақ материалдары',
                                            ),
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
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  context.tr(
                                    'Если перевод отсутствует, пользователи увидят заполненную версию.',
                                    'Аудармасы болмаса, қолданушылар толтырылған нұсқаны көреді.',
                                  ),
                                  style: caption,
                                ),
                              ),
                              field(
                                context.tr('Название', 'Атауы'),
                                d['title'],
                                lang,
                                required: true,
                              ),
                              if (passage)
                                field(
                                  context.tr('Общий текст', 'Ортақ мәтін'),
                                  d['passage'],
                                  lang,
                                  lines: 5,
                                  required: true,
                                )
                              else ...[
                                field(
                                  context.tr(
                                    'Ссылка на видео · HTTPS',
                                    'Видео сілтемесі · HTTPS',
                                  ),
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
                                  context.tr(
                                    'Формат заданий',
                                    'Тапсырма форматы',
                                  ),
                                  readingGroup.toString(),
                                  {
                                    '0': context.tr('Тренировка', 'Жаттығу'),
                                    '2': context.tr(
                                      'ҰБТ · два текста (2 + 3)',
                                      'ҰБТ · екі мәтін (2 + 3)',
                                    ),
                                    '5': context.tr(
                                      'ҰБТ · один текст (5)',
                                      'ҰБТ · бір мәтін (5)',
                                    ),
                                  },
                                  (v) => d['passages'] = v == '2'
                                      ? [2, 3]
                                      : v == '5'
                                      ? [5]
                                      : [],
                                ),
                              if (readingGroup != 0)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 14),
                                  child: Text(
                                    context.tr(
                                      'При публикации текст первого вопроса заменит текст всего блока. В формате 2 + 3 второй блок начинается с вопроса 3.',
                                      'Жариялағанда бірінші сұрақтың мәтіні бүкіл блокқа қолданылады. 2 + 3 форматында екінші блок 3-сұрақтан басталады.',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: importCsv,
                              icon: const Icon(Icons.upload_file),
                              label: Text(
                                '${context.tr('Добавить из CSV', 'CSV арқылы қосу')} (${lang.toUpperCase()})',
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => downloadCsv(
                                csvTemplate(widget.subject == 'reading'),
                              ),
                              icon: const Icon(Icons.download),
                              label: Text(
                                context.tr('Скачать шаблон', 'Үлгіні жүктеу'),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            context.tr(
                              'CSV в UTF-8. В столбце correct укажите A, B, C или D.',
                              'CSV файлын UTF-8 форматында сақтаңыз. correct бағанына A, B, C немесе D жазыңыз.',
                            ),
                            style: caption,
                          ),
                        ),
                        for (final (i, q) in questions.indexed)
                          Container(
                            key: anchor(q['id']),
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: panel,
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
                                        context.tr(
                                          'Вопрос ${i + 1}',
                                          '${i + 1}-сұрақ',
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    if (!passage)
                                      IconButton(
                                        tooltip: context.tr(
                                          'Дублировать вопрос',
                                          'Сұрақты көшіру',
                                        ),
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
                                        tooltip: context.tr(
                                          'Убрать вопрос',
                                          'Сұрақты алып тастау',
                                        ),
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
                                    context.tr(
                                      'Сложность ҰБТ',
                                      'ҰБТ күрделілігі',
                                    ),
                                    q['_level'] ?? 'A',
                                    {
                                      'A': context.tr(
                                        'A · Базовый',
                                        'A · Базалық',
                                      ),
                                      'B': context.tr(
                                        'B · Средний',
                                        'B · Орташа',
                                      ),
                                      'C': context.tr(
                                        'C · Высокий',
                                        'C · Жоғары',
                                      ),
                                    },
                                    (v) => q['_level'] = v,
                                  ),
                                  selectValue(
                                    context.tr('Раздел ҰБТ', 'ҰБТ бөлімі'),
                                    q['_domain'] ?? '1',
                                    {
                                      '1': context.tr(
                                        'Числовые рассуждения',
                                        'Сандық пайымдау',
                                      ),
                                      '2': context.tr(
                                        'Данные и вероятность',
                                        'Деректер мен ықтималдық',
                                      ),
                                      '3': context.tr(
                                        'Изменения и зависимости',
                                        'Өзгерістер мен тәуелділіктер',
                                      ),
                                      '4': context.tr(
                                        'Пространство и форма',
                                        'Кеңістік пен пішін',
                                      ),
                                    },
                                    (v) => q['_domain'] = v,
                                  ),
                                ],
                                if (q['context'] != null && startsText(i)) ...[
                                  field(
                                    context.tr(
                                      'Заголовок текста',
                                      'Мәтін тақырыбы',
                                    ),
                                    q['context']['title'],
                                    lang,
                                  ),
                                  field(
                                    context.tr(
                                      'Текст для чтения',
                                      'Оқуға арналған мәтін',
                                    ),
                                    q['context']['body'],
                                    lang,
                                    lines: 4,
                                  ),
                                ],
                                field(
                                  context.tr('Задание', 'Тапсырма'),
                                  q['prompt'],
                                  lang,
                                  lines: 2,
                                  required: true,
                                ),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    context.tr(
                                      'Отметьте правильный ответ слева',
                                      'Сол жақтан дұрыс жауапты белгілеңіз',
                                    ),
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
                                          tooltip: context.tr(
                                            'Правильный ответ · ${j + 1}',
                                            'Дұрыс жауап · ${j + 1}',
                                          ),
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
                                          context.tr(
                                            'Ответ ${j + 1}',
                                            '${j + 1}-жауап',
                                          ),
                                          q['options'][j],
                                          lang,
                                          required: true,
                                          lines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                field(
                                  context.tr('Объяснение', 'Түсіндірме'),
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
                            label: Text(
                              context.tr('Добавить вопрос', 'Сұрақ қосу'),
                            ),
                          ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: publish,
                          child: Text(
                            context.tr(
                              'Проверить перед публикацией',
                              'Жариялау алдында тексеру',
                            ),
                          ),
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
