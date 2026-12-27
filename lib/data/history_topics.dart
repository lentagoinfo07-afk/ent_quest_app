import 'dart:convert';
import 'package:flutter/services.dart';
import 'repository.dart';

// Keep topic numbers and question order stable for saved progress.
Future<List<Map<String, dynamic>>> courseHistoryTopics(
  List<LessonRef> lessons,
  bool kk,
) async {
  final lang = kk ? 'kk' : 'ru';
  final loaded = await Future.wait([
    for (final ref in lessons)
      if (ref.subject == 'history') ref.load(),
  ]);
  final questions = {
    for (final l in loaded)
      for (final q in l.questions) q.id: q,
  };
  final khan = kk
      ? 'Орта ғасырлар және Қазақ хандығы'
      : 'Средневековье и Казахское ханство';
  final modern = kk ? 'XVIII–XIX ғасырлар' : 'XVIII–XIX века';
  final twentieth = kk ? 'ХХ ғасырдағы Қазақстан' : 'Казахстан в XX веке';
  final independent = kk ? 'Тәуелсіз Қазақстан' : 'Независимый Казахстан';
  final topics = [
    (
      54,
      khan,
      'Түркістан және Ясауи кесенесі',
      'Туркестан и мавзолей Ясави',
      [3],
    ),
    (
      55,
      khan,
      'Қазақ хандығының құрылуы',
      'Образование Казахского ханства',
      [1],
    ),
    (
      56,
      khan,
      'Қасым хан мен Тәуке ханның заңдары',
      'Законы Касым-хана и Тауке-хана',
      [7, 2],
    ),
    (57, khan, 'Орбұлақ шайқасы', 'Орбулакская битва', [9]),
    (58, modern, 'Ақтабан шұбырынды', 'Годы великого бедствия', [8]),
    (
      59,
      modern,
      'Кенесары Қасымұлы бастаған көтеріліс',
      'Восстание Кенесары Касымова',
      [10],
    ),
    (
      60,
      modern,
      'Ыбырай Алтынсарин мен Абай Құнанбайұлы',
      'Ибрай Алтынсарин и Абай Кунанбаев',
      [11, 12],
    ),
    (
      61,
      twentieth,
      '1916 жылғы ұлт-азаттық көтеріліс',
      'Национально-освободительное восстание 1916 года',
      [13],
    ),
    (62, twentieth, 'Алаш автономиясы', 'Автономия Алаш', [4, 5]),
    (63, twentieth, 'Байқоңыр және ғарыш', 'Байконур и космос', [14]),
    (
      64,
      twentieth,
      'Семей полигонының жабылуы',
      'Закрытие Семипалатинского полигона',
      [16],
    ),
    (65, independent, 'Тәуелсіздік және БҰҰ', 'Независимость и ООН', [15, 19]),
    (
      66,
      independent,
      'Ұлттық валюта және Конституция',
      'Национальная валюта и Конституция',
      [18, 17],
    ),
    (67, independent, 'Елорданың көшірілуі', 'Перенос столицы', [20]),
  ];
  final items = <Map<String, dynamic>>[];
  for (final (number, chapter, kz, ru, ids) in topics) {
    final qs = [for (final id in ids) ?questions['his-$id']];
    if (qs.length != ids.length) continue;
    final context = qs.first.context?.body.of(lang);
    items.add({
      'number': '$number',
      'chapter': chapter,
      'title': kk ? kz : ru,
      'contextId': qs.first.id,
      'question': qs.first.prompt.of(lang),
      'answer': context ?? qs.map((q) => q.explanation.of(lang)).join('\n\n'),
      'quiz': [
        for (final q in qs)
          <String, dynamic>{
            'contextId': q.id,
            'prompt': q.prompt.of(lang),
            'explanation': q.explanation.of(lang),
            'passage': q.context?.body.of(lang),
            'passageTitle': q.context?.title.of(lang),
            'options': [for (final o in q.options) o.of(lang)],
            'correct': q.options[q.correctIndex].of(lang),
          },
      ],
    });
  }
  return items;
}

Future<Map<String, dynamic>> historyBook(
  List<LessonRef> lessons,
  bool kk,
) async {
  final raw = await rootBundle.loadString(
    kk ? 'assets/data/history5_kk.json' : 'assets/data/history5.json',
  );
  final data = jsonDecode(raw) as Map<String, dynamic>;
  (data['items'] as List).addAll(await courseHistoryTopics(lessons, kk));
  return data;
}

String historyMediaId(String number) => 'history-media-$number';
