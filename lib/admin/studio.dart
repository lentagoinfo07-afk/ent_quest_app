import 'workspace.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../data/publications.dart';
import '../data/repository.dart';

import 'history_editor.dart';
import 'lesson_editor.dart';
import 'overview.dart';
import 'catalog.dart';
import 'students.dart';
import 'studio_shell.dart';

class Studio extends StatefulWidget {
  const Studio({super.key, this.signOut});
  final VoidCallback? signOut;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  bool busy = true, loading = true;
  String? error;
  final message = TextEditingController();
  int tab = 0;
  late ContentBundle base, catalog;
  Json entries = {}, drafts = {};
  late String draftKey;
  Future<bool> saveDrafts(Json next) async {
    try {
      await SharedPreferencesAsync().setString(draftKey, jsonEncode(next));
      if (mounted) setState(() => drafts = next);
      return true;
    } catch (_) {
      if (mounted) toast('Не удалось сохранить черновики на устройстве');
      return false;
    }
  }

  List<Json> students = [];
  String? subject;
  String draftSearch = '';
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
      busy = loading = true;
      error = null;
    });
    try {
      if (!await Publications.authorized()) {
        error = 'Доступ только для редакторов';
        return;
      }
      final owner = Publications.local
          ? 'demo'
          : Publications.db.auth.currentUser!.id;
      draftKey = 'studio.drafts.${Publications.cache}.$owner';
      drafts = jsonDecode(
        await SharedPreferencesAsync().getString(draftKey) ?? '{}',
      );
      base = await ContentRepository.load();
      entries = await Publications.read();
      catalog = await Publications.bundle(entries);
      students = Publications.local && Publications.demo
          ? demoStudents
          : await Publications.students();
      if (!mounted) return;
      message.text = entries['notice']?['text'] ?? '';
    } catch (_) {
      error =
          'Кабинет недоступен. Проверьте подключение, права редактора и миграцию Supabase.';
    } finally {
      if (mounted) setState(() => busy = loading = false);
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
      if (drafts.containsKey(id) &&
          body['hidden'] != true &&
          body['questions'] != null) {
        await saveDrafts({...drafts}..remove(id));
      }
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
      if (section.subject == 'reading') 'passages': lesson?.passages ?? [],
      'questions': lesson == null ? [] : await lesson.rawQuestions(),
    };
    if (lesson != null) {
      if (section.subject == 'math') {
        draft['questions'] = [
          for (final (i, q) in (draft['questions'] as List).indexed)
            {
              ...q as Map,
              '_level': i < lesson.levels.length ? lesson.levels[i] : 'A',
              '_domain': i < lesson.domains.length ? lesson.domains[i] : '1',
            },
        ];
      }
      final source = await lesson.load();
      draft['media'] = {
        for (final lang in ['ru', 'kk', 'en'])
          lang: {
            ...?lesson.media[lang] as Map?,
            if (lesson.subject != 'reading' &&
                (lesson.media[lang]?['description'] ?? '') == '')
              'description': source.notes(lang).join('\n\n'),
          },
      };
    }
    if (!mounted) return;
    await editDraft(id, section.subject, draft);
  }

  Future<void> editDraft(String id, String subject, Json draft) async {
    if (!mounted) return;
    if (drafts.containsKey(id) && !identical(draft, drafts[id]['data'])) {
      final resume = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Есть черновик'),
          content: const Text(
            'Открыть сохранённые изменения на этом устройстве?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Открыть опубликованное'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Продолжить'),
            ),
          ],
        ),
      );
      if (!mounted || resume == null) return;
      if (resume) draft = drafts[id]['data'];
    }
    final result = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) => LessonEditor(
          id: id,
          subject: subject,
          draft: jsonDecode(jsonEncode(draft)),
        ),
      ),
    );
    if (result == null || !mounted) return;
    final onlySave = result.remove('_draft') == true;
    final stored = await saveDrafts({
      ...drafts,
      id: {'data': result, 'subject': subject},
    });
    if (!mounted) return;
    if (!onlySave) {
      await publish(id, result);
    } else if (stored) {
      toast('Черновик сохранён на устройстве');
    }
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

  Future<void> restore(
    CourseSection section,
    MapEntry<String, dynamic> entry,
  ) async {
    final original = section.lessons
        .where((l) => l.id == entry.key)
        .firstOrNull;
    final saved = entry.value['restore'];
    if (saved == null && original == null) {
      toast('Исходный урок не найден. Обновите каталог.');
      return;
    }
    final body =
        saved ??
        {
          'section': section.id,
          'title': {
            'ru': original!.title.ru,
            'kk': original.title.kk,
            'en': original.title.en,
          },
          'media': original.media,
          'questions': await original.rawQuestions(),
        };
    if (mounted) await publish(entry.key, Map<String, dynamic>.from(body));
  }

  @override
  Widget build(BuildContext context) => StudioShell(
    tab: tab,
    drafts: drafts.length,
    showHeader: error != null,
    select: (i) => setState(() {
      draftSearch = '';
      tab = i;
      subject = null;
    }),
    reload: busy ? null : load,
    signOut: widget.signOut,
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(error!, textAlign: TextAlign.center),
            ),
          )
        : AbsorbPointer(
            absorbing: busy,
            child: switch (tab) {
              0 => Overview(
                refresh: busy ? null : load,
                viewStudents: () => setState(() => tab = 2),
                published: entries["notice"]?["text"] ?? "",
                catalog: catalog,
                students: students,
                message: message,
                open: (id) => setState(() {
                  subject = id;
                  tab = 1;
                }),
                announce: (text) => publish('notice', {'text': text}),
              ),
              1 => Catalog(
                base: base,
                catalog: catalog,
                entries: entries,
                initialSubject: subject,
                edit: editor,
                hide: hide,
                restore: restore,
                history: () =>
                    editHistory(context, catalog, entries, editDraft, editor),
              ),
              2 => Students(
                students: students,
                demo: Publications.local && Publications.demo,
              ),
              _ => ListView(
                children: [
                  if (drafts.isEmpty)
                    EmptyPanel(
                      Icons.edit_note_rounded,
                      'Нет черновиков',
                      'В редакторе урока нажмите «В черновики». Сохранённые материалы видны только вам на этом устройстве.',
                      action: FilledButton.icon(
                        onPressed: () => setState(() => tab = 1),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: const Text('Открыть каталог'),
                      ),
                    )
                  else ...[
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Черновики хранятся на этом устройстве. Ученики их не видят.',
                        style: caption,
                      ),
                    ),
                    Finder(
                      'Поиск по названию урока',
                      (v) => setState(() => draftSearch = v),
                    ),
                    const SizedBox(height: 16),
                    if (!drafts.values.any(
                      (e) => e['data']['title'].values
                          .join(' ')
                          .toLowerCase()
                          .contains(draftSearch),
                    ))
                      const EmptyPanel(
                        Icons.search_off,
                        'Ничего не найдено',
                        'Попробуйте другое название.',
                      ),
                  ],
                  for (final e in drafts.entries.toList().reversed)
                    if (e.value['data']['title'].values
                        .join(' ')
                        .toLowerCase()
                        .contains(draftSearch))
                      StudioPanel(
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: BadgeIcon(subjectIcon(e.value["subject"])),
                            titleTextStyle: strong,
                            subtitleTextStyle: caption,
                            title: Text(
                              [
                                        for (final l in ['ru', 'kk', 'en'])
                                          e.value['data']['title'][l],
                                      ]
                                      .whereType<String>()
                                      .where((s) => s.isNotEmpty)
                                      .firstOrNull ??
                                  'Без названия',
                            ),
                            subtitle: Text(
                              "${base.subjects.firstWhere((s) => s.id == e.value['subject']).title.ru} · Вопросов — ${e.value['data']['questions'].length}",
                            ),
                            onTap: () => editDraft(
                              e.key,
                              e.value['subject'],
                              e.value['data'],
                            ),
                            trailing: IconButton(
                              color: muted,
                              tooltip: 'Удалить черновик',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final yes = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Удалить черновик?'),
                                    content: const Text(
                                      'Опубликованные материалы останутся без изменений.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Отмена'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Удалить'),
                                      ),
                                    ],
                                  ),
                                );
                                if (yes == true && mounted) {
                                  await saveDrafts({...drafts}..remove(e.key));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                ],
              ),
            },
          ),
  );
}
