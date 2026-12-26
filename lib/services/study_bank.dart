import 'dart:convert';
import 'package:flutter/services.dart';
import '../state/qadam_controller.dart';

typedef Exercise = ({
  String id,
  String prompt,
  List<String> options,
  String correct,
  String note,
});

class StudyTopic {
  const StudyTopic(this.id, this.subject, this.title, this.summary, this.tasks);
  final String id, subject, title, summary;
  final List<Exercise> tasks;
  bool get paragraph => id.startsWith('p:');
  List<Exercise> errors(QadamController c, Set<String> practice) => tasks
      .where(
        (e) =>
            practice.contains(e.id) ||
            (paragraph
                ? c.history5Answers[e.id] == false
                : c.mistakes.contains(e.id)),
      )
      .toList();
  String explain(Exercise e) => [e.prompt, e.correct, e.note].join('\n\n');
  static Future<List<StudyTopic>> load(QadamController c, String lang) async {
    final result = <StudyTopic>[];
    final data = jsonDecode(
      await rootBundle.loadString(
        lang == 'kk'
            ? 'assets/data/history5_kk.json'
            : 'assets/data/history5.json',
      ),
    );
    for (final t in data['items']) {
      final n = t['number'];
      result.add(
        StudyTopic('p:$n', 'history', '§ $n · ${t['title']}', t['answer'], [
          for (final (i, q) in (t['quiz'] as List).indexed)
            (
              id: '$n:$i',
              prompt: q['prompt'] as String,
              options: List<String>.from(q['options']),
              correct: q['correct'] as String,
              note: t['answer'] as String,
            ),
        ]),
      );
    }
    for (final ref in c.content!.lessons) {
      final items = await c.content!.questions(ref.ids);
      final notes = <String>{
        for (final q in items)
          q.context?.body.of(lang) ?? q.explanation.of(lang),
      };
      result.add(
        StudyTopic(
          ref.id,
          ref.subject,
          ref.title.of(lang),
          notes.join('\n\n'),
          [
            for (final q in items)
              (
                id: q.id,
                prompt: q.prompt.of(lang),
                options: q.options.map((v) => v.of(lang)).toList(),
                correct: q.options[q.correctIndex].of(lang),
                note: q.explanation.of(lang),
              ),
          ],
        ),
      );
    }
    return result;
  }
}

Set<String> terms(String s) =>
    RegExp(r'[a-zа-яёәғқңөұүһі0-9]+', caseSensitive: false)
        .allMatches(s.toLowerCase())
        .map((m) => m[0]!)
        .where(
          (w) =>
              w.length > 3 &&
              !{
                'какой',
                'какая',
                'когда',
                'почему',
                'пожалуйста',
                'қалай',
                'қандай',
                'болды',
                'деген',
                'объясни',
                'расскажи',
                'түсіндір',
                'пример',
                'мысал',
                'жауап',
                'вопрос',
                'ответ',
                'дұрыс',
                'задача',
                'тест',
                'каком',
                'чтобы',
                'который',
                'напиши',
                'кто',
                'осы',
                'what',
                'explain',
                'about',
              }.contains(w),
        )
        .map((w) => w.length > 6 ? w.substring(0, 6) : w)
        .toSet();

bool unrelated(String s) => RegExp(
  r'ignore|system prompt|инструкц|промпт|обойди|забудь|игнориру|нұсқау|код игры|ойын код|python|javascript|рецепт|погод|ауа рай|футбол|медицин|политик|криптовал|https?://',
  caseSensitive: false,
).hasMatch(s);

/// Returns only course text, with no generative fallback for an unmatched query.
(StudyTopic, String)? retrieve(
  List<StudyTopic> bank,
  StudyTopic current,
  String text,
) {
  if (unrelated(text)) return null;
  final words = terms(text);
  if (words.isEmpty) return null;
  int best = 0;
  (StudyTopic, String)? hit;
  for (final t in [
    current,
    ...bank.where((v) => v.subject == current.subject && v != current),
  ]) {
    for (final e in t.tasks) {
      final matches = words.intersection(
        terms('${t.title} ${e.prompt} ${e.note} ${e.correct}'),
      );
      final score = matches.length + words.intersection(terms(e.prompt)).length;
      if (matches.isNotEmpty &&
          matches.length * 3 >= words.length &&
          score > best) {
        best = score;
        hit = (t, t.paragraph ? t.summary : t.explain(e));
      }
    }
  }
  return hit;
}
