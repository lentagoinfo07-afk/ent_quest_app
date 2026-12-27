import 'package:flutter/material.dart';
import '../data/publications.dart';
import '../data/history_topics.dart';
import '../data/repository.dart';

Json historyDraft(Json ru, Json kk, Json? saved, Set<String> caseIds) {
  List core(Json t) => [
    for (final q in t['quiz'])
      if (!caseIds.contains(q['contextId'])) q,
  ];
  final r = core(ru), k = core(kk);
  List aligned(int i) {
    final opts = List.of(k[i]['options']);
    final correct = opts.removeAt(opts.indexOf(k[i]['correct']));
    opts.insert(r[i]['options'].indexOf(r[i]['correct']), correct);
    return opts;
  }

  return {
    'title': {'ru': ru['title'], 'kk': kk['title']},
    'media': saved?['media'] ?? {},
    'questions':
        saved?['questions'] ??
        [
          for (int i = 0; i < r.length; i++)
            {
              'id': 'topic-${ru['number']}-$i',
              'subject': 'history',
              'prompt': {'ru': r[i]['prompt'], 'kk': k[i]['prompt']},
              'explanation': {
                'ru': r[i]['explanation'] ?? '',
                'kk': k[i]['explanation'] ?? '',
              },
              'options': [
                for (int j = 0; j < r[i]['options'].length; j++)
                  {'ru': r[i]['options'][j], 'kk': aligned(i)[j]},
              ],
              'correctIndex': r[i]['options'].indexOf(r[i]['correct']),
            },
        ],
  };
}

Future<void> editHistory(
  BuildContext context,
  ContentBundle catalog,
  Json entries,
  Future<void> Function(String, String, Json) edit,
) async {
  final books = await Future.wait([
    historyBook(catalog, true),
    historyBook(catalog, false),
  ]);
  if (!context.mounted) return;
  final topics = (books.last['items'] as List).cast<Json>();
  final kaz = {for (final t in books.first['items']) t['number']: t};
  final cases = {for (final ref in catalog.historyCases) ref.id: ref};
  String query = '';
  final choice = await showModalBottomSheet<(Json, bool)>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: FractionallySizedBox(
          heightFactor: .88,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Название темы или главы',
                  ),
                  onChanged: (s) =>
                      update(() => query = s.trim().toLowerCase()),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final t in topics)
                      if ([
                        t['title'],
                        t['chapter'],
                        kaz[t['number']]['title'],
                        kaz[t['number']]['chapter'],
                      ].join(' ').toLowerCase().contains(query))
                        ExpansionTile(
                          title: Text(t['title']),
                          subtitle: Text(t['chapter']),
                          children: [
                            ListTile(
                              leading: const Icon(Icons.menu_book),
                              title: const Text('Урок и тест'),
                              subtitle: const Text(
                                'Название, видео, конспект и вопросы',
                              ),
                              onTap: () => Navigator.pop(ctx, (t, false)),
                            ),
                            if (cases.containsKey(
                              "history-case-${t['number']}",
                            ))
                              ListTile(
                                leading: const Icon(Icons.quiz_outlined),
                                title: const Text('Задания по тексту · ҰБТ'),
                                subtitle: const Text(
                                  'Общий текст и пять вопросов',
                                ),
                                onTap: () => Navigator.pop(ctx, (t, true)),
                              ),
                          ],
                        ),
                    if (query.isNotEmpty &&
                        !topics.any(
                          (t) => [
                            t['title'],
                            t['chapter'],
                            kaz[t['number']]['title'],
                            kaz[t['number']]['chapter'],
                          ].join(' ').toLowerCase().contains(query),
                        ))
                      const Center(child: Text('Темы не найдены')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final (t, isCase) = choice;
  final n = t['number'];
  final ref = cases['history-case-$n'];
  if (isCase && ref != null) {
    final qs = await ref.rawQuestions();
    final source = qs.first['context'];
    await edit(ref.id, 'history', {
      'title': source['title'],
      'passage': source['body'],
      'media': {},
      'questions': [
        for (final q in qs) Map<String, dynamic>.from(q)..remove('context'),
      ],
    });
  } else {
    final id = historyMediaId(n);
    await edit(
      id,
      'history',
      historyDraft(t, kaz[n], entries[id], ref?.ids.toSet() ?? {}),
    );
  }
}
