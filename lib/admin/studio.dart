import 'studio_language.dart';
import 'campaigns.dart';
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
import '../data/motivation.dart';
import 'motivation_editor.dart';

class Studio extends StatefulWidget {
  const Studio({super.key, this.signOut});
  final VoidCallback? signOut;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  bool busy = true, loading = true;
  (String, String)? error;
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
      if (mounted) {
        toast(
          context.tr(
            'Не удалось сохранить черновики на устройстве',
            'Жобаларды құрылғыға сақтау мүмкін болмады',
          ),
        );
      }
      return false;
    }
  }

  List<Json> students = [];
  List<Json>? activity;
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
        error = (
          'Доступ только для редакторов',
          'Тек редакторларға рұқсат берілген',
        );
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
      if (!Publications.local) {
        try {
          activity = List<Json>.from(
            await Publications.db.rpc('qadam_activity'),
          );
        } catch (_) {
          activity = null;
        }
      }
      if (!mounted) return;
      message.text = entries['notice']?['text'] ?? '';
    } catch (_) {
      error = (
        'Кабинет недоступен. Проверьте подключение, права редактора и миграцию Supabase.',
        'Кабинет қолжетімсіз. Байланысты, редактор құқығын және Supabase баптауларын тексеріңіз.',
      );
    } finally {
      if (mounted) setState(() => busy = loading = false);
    }
  }

  void toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> editMotivation() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final value = await Motivation.read();
      if (!mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            MotivationEditor(value: value, save: (next) => next.publish()),
      );
      if (saved == true && mounted) {
        toast(context.tr('Опубликовано', 'Жарияланды'));
      }
    } catch (_) {
      if (mounted) {
        toast(
          context.tr(
            'Не удалось загрузить мотивацию',
            'Мотивация мәтіні жүктелмеді',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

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
      if (mounted) toast(context.tr('Опубликовано', 'Жарияланды'));
    } on FormatException {
      if (mounted) {
        toast(
          context.tr(
            'Оставьте хотя бы один урок и тест по каждому предмету.',
            'Әр пәнде кемінде бір сабақ пен тест қалдырыңыз.',
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        toast(
          context.tr(
            'Изменения не опубликованы. Проверьте связь и доступ.',
            'Өзгерістер жарияланбады. Байланыс пен рұқсатты тексеріңіз.',
          ),
        );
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
          title: Text(context.tr('Есть черновик', 'Сақталған жоба бар')),
          content: Text(
            context.tr(
              'Открыть сохранённые изменения на этом устройстве?',
              'Осы құрылғыда сақталған өзгерістерді ашасыз ба?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                context.tr('Открыть опубликованное', 'Жарияланғанын ашу'),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.tr('Продолжить', 'Жалғастыру')),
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
      toast(
        context.tr(
          'Черновик сохранён на устройстве',
          'Жоба құрылғыда сақталды',
        ),
      );
    }
  }

  Future<void> hide(CourseSection s, LessonRef lesson) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          context.tr('Снять с публикации?', 'Жариялаудан алу керек пе?'),
        ),
        content: Text(lesson.title.of(context.studioLang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('Отмена', 'Бас тарту')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Скрыть', 'Жасыру')),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await publish(lesson.id, {
      'section': s.id,
      'hidden': true,
      'title': {'ru': lesson.title.ru, 'kk': lesson.title.kk},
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
      toast(
        context.tr(
          'Исходный урок не найден. Обновите каталог.',
          'Бастапқы сабақ табылмады. Каталогты жаңартыңыз.',
        ),
      );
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
    subject: subject,
    onSubject: (id) => setState(() {
      tab = 1;
      subject = id;
    }),
    onMotivation: error == null && !loading ? editMotivation : null,
    onNotice: busy || error != null
        ? null
        : () => editNotice(
            context,
            message,
            entries['notice']?['text'] ?? '',
            (text) => publish('notice', {'text': text}),
          ),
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
              child: Text(
                context.tr(error!.$1, error!.$2),
                textAlign: TextAlign.center,
              ),
            ),
          )
        : AbsorbPointer(
            absorbing: busy,
            child: switch (tab) {
              0 || 4 => Overview(
                create: () => createStudioLesson(context, base, editor),
                rows: activity,
                drafts: drafts.length,
                key: ValueKey(tab),
                details: tab == 4,
                onDrafts: () => setState(() {
                  draftSearch = "";
                  tab = 3;
                }),
                analytics: () => setState(() => tab = 4),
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
              5 => const Campaigns(),
              1 => Catalog(
                key: ValueKey(subject),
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
                      context.tr('Нет черновиков', 'Жобалар жоқ'),
                      context.tr(
                        'В редакторе урока нажмите «В черновики». Сохранённые материалы видны только вам на этом устройстве.',
                        'Сабақты өңдеу кезінде «Жобаға сақтау» батырмасын басыңыз. Сақталған материалдар осы құрылғыда тек сізге көрінеді.',
                      ),
                      action: FilledButton.icon(
                        onPressed: () => setState(() => tab = 1),
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(
                          context.tr('Открыть каталог', 'Каталогты ашу'),
                        ),
                      ),
                    )
                  else ...[
                    Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        context.tr(
                          'Черновики хранятся на этом устройстве. Они видны только вам.',
                          'Жобалар осы құрылғыда сақталады. Оларды тек сіз көресіз.',
                        ),
                        style: caption,
                      ),
                    ),
                    Finder(
                      context.tr(
                        'Поиск по названию урока',
                        'Сабақ атауы бойынша іздеу',
                      ),
                      (v) => setState(() => draftSearch = v),
                    ),
                    const SizedBox(height: 16),
                    if (!drafts.values.any(
                      (e) => e['data']['title'].values
                          .join(' ')
                          .toLowerCase()
                          .contains(draftSearch),
                    ))
                      EmptyPanel(
                        Icons.search_off,
                        context.tr('Ничего не найдено', 'Ештеңе табылмады'),
                        context.tr(
                          'Попробуйте другое название.',
                          'Басқа атауды енгізіңіз.',
                        ),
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
                                        for (final l in [
                                          context.studioLang,
                                          'ru',
                                          'kk',
                                          'en',
                                        ])
                                          e.value['data']['title'][l],
                                      ]
                                      .whereType<String>()
                                      .where((s) => s.isNotEmpty)
                                      .firstOrNull ??
                                  context.tr('Без названия', 'Атаусыз'),
                            ),
                            subtitle: Text(
                              "${base.subjects.firstWhere((s) => s.id == e.value['subject']).title.of(context.studioLang)} · ${context.tr('Вопросов', 'Сұрақтар')} — ${e.value['data']['questions'].length}",
                            ),
                            onTap: () => editDraft(
                              e.key,
                              e.value['subject'],
                              e.value['data'],
                            ),
                            trailing: IconButton(
                              color: muted,
                              tooltip: context.tr(
                                'Удалить черновик',
                                'Жобаны жою',
                              ),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final yes = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(
                                      context.tr(
                                        'Удалить черновик?',
                                        'Жобаны жоясыз ба?',
                                      ),
                                    ),
                                    content: Text(
                                      context.tr(
                                        'Опубликованные материалы останутся без изменений.',
                                        'Жарияланған материалдар өзгеріссіз қалады.',
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: Text(
                                          context.tr('Отмена', 'Бас тарту'),
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: Text(
                                          context.tr('Удалить', 'Жою'),
                                        ),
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
