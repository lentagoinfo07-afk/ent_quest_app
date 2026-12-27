import 'dart:convert';

import 'package:flutter/services.dart';

import '../data/models.dart';
import '../state/qadam_controller.dart';
import 'tutor_models.dart';

part 'tutor_search.dart';

/// Offline answers are compiled from Qadam material, never from untrusted text.
class TutorEngine {
  TutorEngine(this.controller);

  final QadamController controller;
  final _catalogs = <String, Future<List<_Entry>>>{};

  static TutorAction intentFor(TutorAction action, String message) =>
      action == TutorAction.explain
      ? _intent(message.trim().toLowerCase())
      : action;

  Future<TutorReply> answer({
    required String subject,
    required String lang,
    required TutorAction action,
    String message = '',
    String? contextId,
    String? picked,
    int variation = 0,
    QuizRound? round,
  }) async {
    final kk = lang == 'kk';
    final lock = TutorReply(
      text: kk
          ? 'Сынама ҰБТ кезінде көмек қолжетімсіз. Тест аяқталған соң қателерді бірге талдаймыз.'
          : 'Во время пробного ЕНТ помощь недоступна. Разберём ошибки после теста.',
      blocked: true,
    );
    if (controller.mockExamActive) return lock;
    final refusal = TutorReply(
      text: kk
          ? 'Мен тек Қазақстан тарихы, математикалық сауаттылық және оқу сауаттылығы бойынша көмектесемін. Қай пәнді қарастырамыз?'
          : 'Я помогаю только по истории Казахстана, математической и читательской грамотности. Какой предмет разберём?',
      blocked: true,
    );
    final missing = TutorReply(
      text: subject == 'history'
          ? (kk
                ? 'Qadam материалдарында бұл сұраққа нақты жауап табылмады. Тақырып атауын немесе параграфтың нөмірін нақтылай аласың ба?'
                : 'В материалах Qadam не нашёл точного ответа. Уточни тему или номер параграфа.')
          : (kk
                ? 'Qadam материалдарында бұл сұраққа нақты жауап табылмады. Пәннен тақырып таңдап көр.'
                : 'В материалах Qadam не нашёл точного ответа. Выбери тему из списка по этому предмету.'),
    );
    if (!const {'history', 'math', 'reading'}.contains(subject) ||
        message.length > 1000 ||
        _disallowed(message)) {
      return refusal;
    }
    if (controller.content == null) return missing;
    final language = kk ? 'kk' : 'ru';
    final key = '$subject/$language/${controller.catalogRevision}';
    final List<_Entry> entries;
    try {
      entries = await _catalogs.putIfAbsent(
        key,
        () => _loadEntries(controller, subject, language),
      );
    } catch (_) {
      _catalogs.remove(key);
      return controller.mockExamActive ? lock : missing;
    }
    if (controller.mockExamActive) return lock;
    if (entries.isEmpty) return missing;
    final text = message.trim().toLowerCase();
    final search = _find(entries, subject, text);
    if (search.outOfScope) return refusal;
    if (search.unknown) return missing;
    final context = entries
        .where((e) => e.id == contextId || e.group == contextId)
        .firstOrNull;
    if (contextId != null && context == null && search.match == null) {
      return missing;
    }

    // Only IDs in the selected subject's catalog are eligible for retrieval.
    final errors = entries.where((e) => e.isMistake(controller)).toList();
    final focus = search.match ?? context;
    final intent = intentFor(action, text);
    if (intent == TutorAction.weak) {
      final recommendation = _weak(entries, errors, kk);
      return _unsafeOutput(recommendation.text) ? refusal : recommendation;
    }
    if (intent == TutorAction.mistake && focus == null && errors.isEmpty) {
      return TutorReply(
        text: kk
            ? 'Бұл пән бойынша сақталған қате жоқ. Шағын тесттен бастайық.'
            : 'По этому предмету нет сохранённых ошибок. Начнём с мини-теста.',
      );
    }
    final candidates = intent == TutorAction.mistake ? errors : entries;
    var entry = focus ?? candidates[variation % candidates.length];
    if (intent == TutorAction.mistake &&
        picked == null &&
        !entry.isMistake(controller)) {
      entry = errors.where((e) => e.group == entry.group).firstOrNull ?? entry;
    } else if (focus != null &&
        (intent == TutorAction.quiz || intent == TutorAction.example)) {
      final related = entries
          .where(
            (e) =>
                e.group == entry.group &&
                (entry.quiz.passage == null ||
                    entry.quiz.passage == e.quiz.passage),
          )
          .toList();
      // The UI passes the last returned ID and a step of one on each repeat.
      final step =
          intent == TutorAction.example &&
              text.isEmpty &&
              (entry.isParagraph || entry.quiz.passage != null) &&
              variation == 0
          ? 1
          : variation;
      entry = related[(related.indexOf(entry) + step) % related.length];
    }
    final q = entry.quiz;
    final correct = q.options[q.correctIndex];
    final explanation = q.explanation.replaceAllMapped(
      RegExp(r'\s+((?:Шаг \d+|\d+-қадам)[.:])'),
      (m) => '\n${m[1]}',
    );
    final excerpt = q.passage == null ? '' : '${q.passage}\n\n';
    final reply = switch (intent) {
      TutorAction.explain =>
        search.calculation ??
            (entry.isParagraph
                ? entry.note.replaceFirst('\n', '\n\n')
                : '${entry.note}\n\n$explanation${entry.hint}'),
      TutorAction.summary =>
        entry.isParagraph
            ? [
                entry.title,
                entry.note,
                entries
                    .where((e) => e.group == entry.group)
                    .map(
                      (e) =>
                          '• ${e.quiz.prompt} ${e.quiz.options[e.quiz.correctIndex]}',
                    )
                    .join('\n'),
              ].join('\n\n')
            : '${entry.title}\n\n${q.prompt}\n$correct\n\n$explanation',
      TutorAction.example =>
        '$excerpt${q.prompt}\n\n$explanation\n\n${kk ? "Жауап" : "Ответ"}: $correct',
      TutorAction.mistake => [
        '$excerpt${q.prompt}',
        if (picked != null && q.options.contains(picked) && picked != correct)
          '${kk ? "Сенің жауабың" : "Твой ответ"}: $picked',
        '${kk ? "Дұрыс жауап" : "Верный ответ"}: $correct',
        explanation,
      ].join('\n\n'),
      TutorAction.quiz => kk ? 'Бір жауапты таңда.' : 'Выбери один ответ.',
      TutorAction.weak => throw StateError('Handled above'),
    };

    // The catalog is also the output allowlist; a reply never echoes a prompt,
    // client-supplied answer, or citation that wasn't found in the course.
    if (_unsafeOutput(reply) ||
        (intent == TutorAction.quiz &&
            _unsafeOutput(
              [q.prompt, ...q.options, q.explanation, q.passage].join(' '),
            ))) {
      return refusal;
    }
    TutorQuiz? exercise;
    if (intent == TutorAction.quiz) {
      final others = entries
          .where((e) => e.group == entry.group && e.id != entry.id)
          .map((e) => e.id)
          .toList();
      if (round == null) {
        others.shuffle();
        round = QuizRound([entry.id, ...others.take(2)]);
      } else if (round.ids[round.index] != entry.id ||
          round.ids.any((id) => id != entry.id && !others.contains(id))) {
        return missing;
      }
      exercise = q.forRound(round);
    }
    return TutorReply(
      text: reply,
      quiz: exercise,
      source: entry.source,
      topic: entry.title,
      contextId: entry.id,
    );
  }

  TutorReply _weak(List<_Entry> entries, List<_Entry> errors, bool kk) {
    final sections = <String, int>{};
    for (final entry in errors) {
      sections.update(entry.group, (n) => n + 1, ifAbsent: () => 1);
    }
    final byGroup = <String, _Entry>{for (final e in entries) e.group: e};
    if (sections.isNotEmpty) {
      final ordered = sections.keys.toList()
        ..sort((a, b) => sections[b]!.compareTo(sections[a]!));
      final review = errors.firstWhere((e) => e.group == ordered.first);
      final list = ordered
          .take(3)
          .map((id) => '• ${byGroup[id]!.title} · ${sections[id]}')
          .join('\n');
      return TutorReply(
        text: kk
            ? 'Қайталауды қажет ететін тақырыптар және қате саны\n$list\n\nАлдымен мына сұрақты талдайық. ${review.quiz.prompt}'
            : 'Темы для повторения и число ошибок\n$list\n\nНачни с этого вопроса. ${review.quiz.prompt}',
        source: kk ? 'Qadam · Қателерім' : 'Qadam · Мои ошибки',
        contextId: review.id,
      );
    }
    final recent =
        controller.completedLessons.entries
            .where((p) => byGroup.containsKey(p.key) && p.value.total > 0)
            .toList()
          ..sort(
            (a, b) => (a.value.lastCorrect / a.value.total).compareTo(
              b.value.lastCorrect / b.value.total,
            ),
          );
    if (recent.isNotEmpty &&
        recent.first.value.lastCorrect < recent.first.value.total) {
      final item = recent.first;
      final lesson = byGroup[item.key]!;
      final score = '${item.value.lastCorrect}/${item.value.total}';
      return TutorReply(
        text: kk
            ? '«${lesson.title}» сабағындағы соңғы нәтижең — $score. Осы тақырыпты қайталап, шағын тест тапсырып көр.'
            : 'Последний результат по теме «${lesson.title}» — $score. Повтори эту тему и пройди мини-тест.',
        source: kk ? 'Qadam · Сабақ нәтижелері' : 'Qadam · Результаты уроков',
        contextId: entries.firstWhere((e) => e.group == item.key).id,
      );
    }
    final practiced =
        recent.isNotEmpty ||
        entries.any(
          (e) =>
              controller.seen.contains(e.id) ||
              (e.isParagraph &&
                  controller.history5Answers.containsKey(e.id.substring(3))),
        );
    return TutorReply(
      text: practiced
          ? (kk
                ? 'Қазір бұл пәнде түзетілмеген қате жоқ. Жаңа тақырыппен жаттығып көр.'
                : 'По этому предмету не осталось неисправленных ошибок. Попробуй новую тему.')
          : (kk
                ? 'Әзірге нәтиже аз. Алдымен осы пәннен сабақ немесе жаттығу орында.'
                : 'Пока мало данных. Сначала пройди урок или тренировку по этому предмету.'),
    );
  }
}
