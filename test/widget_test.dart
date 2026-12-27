import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:ent_quest_app/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Kazakh grade five questions preserve Russian progress keys', () async {
    final ru =
        jsonDecode(
              await rootBundle.loadString('assets/data/history5.json'),
            )['items']
            as List;
    final kk =
        jsonDecode(
              await rootBundle.loadString('assets/data/history5_kk.json'),
            )['items']
            as List;
    expect(kk.length, ru.length);
    for (final (index, topic) in kk.indexed) {
      expect(topic['number'], ru[index]['number']);
      expect(topic['quiz'].length, ru[index]['quiz'].length);
      expect(topic['question'], isNot(ru[index]['question']));
      for (final entry in (topic['quiz'] as List).indexed) {
        final q = entry.$2;
        expect(q['prompt'], isNot(ru[index]['quiz'][entry.$1]['prompt']));
        expect((q['options'] as List).toSet(), hasLength(4));
        expect(q['options'], contains(q['correct']));
      }
    }
  });

  test('every grade five topic has two playable questions', () async {
    final book = jsonDecode(
      await rootBundle.loadString('assets/data/history5.json'),
    );
    final prompts = <String>{};
    for (final item in book['items']) {
      expect(item['quiz'], hasLength(3));
      for (final q in item['quiz']) {
        expect(prompts.add(q['prompt']), isTrue);
        expect((q['options'] as List).toSet(), hasLength(4));
        expect(q['options'], contains(q['correct']));
      }
    }
    expect(prompts, hasLength(102));
  });

  test(
    'grade five reading marks persist independently of exam lessons',
    () async {
      SharedPreferences.setMockInitialValues({});
      final c = QadamController(supabase: SupabaseService());
      addTearDown(c.dispose);
      await c.init();
      c.answerHistory5('3–4', 0, 2, false);
      expect(c.studiedHistory5, isEmpty);
      c.answerHistory5('3–4', 1, 2, true);
      expect(c.studiedHistory5, {'3–4'});
      c.studiedHistory5.clear();
      c.restoreHistory5Topics({'3–4': 2, '1': 2});
      expect(c.studiedHistory5, {'3–4'});
      await Future<void>.delayed(Duration.zero);
      final restored = QadamController(supabase: SupabaseService());
      addTearDown(restored.dispose);
      await restored.init();
      expect(restored.studiedHistory5, {'3–4'});
      expect(restored.dailyAnswers[restored.lastActiveDate], 2);
      expect(restored.history5Answers['3–4:0'], isFalse);
      restored.answerHistory5('3–4', 0, 2, true);
      expect(restored.studiedHistory5, {'3–4'});
      expect(restored.history5Answers['3–4:0'], isTrue);
      expect(restored.completedLessons, isEmpty);
      expect(restored.estimatedBlockScore, 0);
      await restored.resetAllProgress();
      expect(restored.studiedHistory5, isEmpty);
      expect(restored.history5Answers, isEmpty);
      expect(restored.dailyAnswers, isEmpty);
    },
  );

  test('first daily answer counts and retry clears the mistake', () async {
    SharedPreferences.setMockInitialValues({});
    final c = QadamController(supabase: SupabaseService())
      ..soundEnabled = false;
    addTearDown(c.dispose);
    c.lastActiveDate = '2000-01-01';
    c.answeredToday = 12;
    c.recordAnswer(questionId: 'a', isCorrect: false);
    expect(c.answeredToday, 1);
    expect(c.mistakes, ['a']);
    c.recordAnswer(questionId: 'a', isCorrect: true);
    expect(c.answeredToday, 2);
    expect(c.mistakes, isEmpty);
    expect(c.xp, 10);
    await Future<void>.delayed(Duration.zero);
  });

  test('a lower retry preserves the best result across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final c = QadamController(supabase: SupabaseService());
    addTearDown(c.dispose);
    await c.init();
    final id = c.content!.lessons.first.id;
    for (final score in [5, 2]) {
      c.finishLesson(lessonId: id, correctCount: score, totalQuestions: 5);
    }
    await Future<void>.delayed(Duration.zero);
    final restored = QadamController(supabase: SupabaseService());
    addTearDown(restored.dispose);
    await restored.init();
    final record = restored.completedLessons[id]!;
    expect(record.bestCorrect, 5);
    expect(record.lastCorrect, 2);
    expect(restored.unlockedYurtParts, 1);
  });

  test(
    'practice clears corrected errors and preserves the mock score',
    () async {
      SharedPreferences.setMockInitialValues({});
      final c = QadamController(supabase: SupabaseService());
      addTearDown(c.dispose);
      await c.init();
      ExamResult result(int total, List<String> wrong) => ExamResult(
        totalCorrect: total - wrong.length,
        totalQuestions: total,
        historyCorrect: total - wrong.length,
        mathCorrect: 0,
        readingCorrect: 0,
        secondsSpent: 20,
        dateIso: '2026-01-01',
        wrongIds: wrong,
      );
      final mock = result(40, ['his-1']);
      c.finishExam(mock, answered: ['his-1'], mock: true);
      c.finishExam(result(2, ['his-2']), answered: ['his-1'], mock: false);
      expect(c.lastExamResult, same(mock));
      expect(c.mistakes, ['his-2']);
      expect(c.answeredToday, 2);
      expect(c.seen, {'his-1'});
      await Future<void>.delayed(Duration.zero);
    },
  );

  test(
    'section advancement persists and sampling prefers unseen items',
    () async {
      SharedPreferences.setMockInitialValues({});
      final c = QadamController(supabase: SupabaseService());
      addTearDown(c.dispose);
      await c.init();
      final bundle = c.content!;
      final first = c.section;
      final seen = first.lessons.first.ids.toSet();
      expect(
        bundle.sample(first.ids, first.lessons.last.ids.length, seen).toSet(),
        first.lessons.last.ids.toSet(),
      );
      expect(
        bundle.sample(first.ids, first.ids.length, seen).toSet(),
        first.ids.toSet(),
      );
      for (final lesson in first.lessons) {
        c.finishLesson(lessonId: lesson.id, correctCount: 4, totalQuestions: 5);
      }
      expect(c.section.id, 'modern');
      expect(c.completedLessonsForSubject('history'), 2);
      expect(c.estimatedBlockScore, 16);
      await Future<void>.delayed(Duration.zero);
      final restored = QadamController(supabase: SupabaseService());
      addTearDown(restored.dispose);
      await restored.init();
      expect(restored.section.id, 'modern');
    },
  );

  test(
    'bundles topic and review lessons and samples 40 unique exam items (20+10+10)',
    () async {
      final bundle = await ContentRepository.load();

      expect(bundle.subjects.length, 3);
      expect(bundle.lessons.where((l) => l.subject == 'math'), hasLength(200));
      expect(
        bundle.lessons.where((l) => l.subject == 'reading'),
        hasLength(200),
      );
      expect(bundle.byQuestion, hasLength(4000));
      for (final subject in ['history', 'math', 'reading']) {
        final ids = [
          ...bundle.subjectIds(subject),
          if (subject == 'history')
            for (final lesson in bundle.historyCases) ...lesson.ids,
        ];
        expect(ids.toSet(), hasLength(subject == 'history' ? 2000 : 1000));
      }
      for (final lesson in bundle.questionSources) {
        final loaded = await lesson.load();
        expect(loaded.questions.map((q) => q.id), lesson.ids);
        expect(
          loaded.questions.length,
          lesson.subject == 'history' ? lesson.ids.length : 5,
        );
        for (final q in loaded.questions) {
          for (final lang in ['kk', 'ru', 'en']) {
            expect(q.options.map((o) => o.of(lang)).toSet(), hasLength(4));
            expect(q.explanation.of(lang), isNotEmpty);
          }
        }
      }

      final firstMock = bundle.mock({});
      final secondMock = bundle.mock(firstMock.toSet());
      expect({...firstMock, ...secondMock}, hasLength(80));
      final examQuestions = await bundle.questions(firstMock);
      expect(examQuestions.length, 40);
      final ids = examQuestions.map((q) => q.id).toSet();
      expect(ids.length, 40);

      expect(examQuestions.where((q) => q.subject == 'history').length, 20);
      expect(examQuestions.where((q) => q.subject == 'math').length, 10);
      expect(examQuestions.where((q) => q.subject == 'reading').length, 10);

      for (final q in examQuestions) {
        expect(q.prompt.kk.trim(), isNotEmpty);
        expect(q.prompt.ru.trim(), isNotEmpty);
        expect(q.prompt.en.trim(), isNotEmpty);
        expect(q.options.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
      }
    },
  );
}
