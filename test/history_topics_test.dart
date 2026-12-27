import 'package:ent_quest_app/data/history_topics.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All history cases have distinct and complete localized tasks',
    () async {
      final course = await ContentRepository.load();
      for (final lang in ['kk', 'ru', 'en']) {
        final prompts = <String>{};
        for (final group in course.historyCases) {
          final lesson = await group.load();
          expect(lesson.questions, hasLength(5));
          for (final q in lesson.questions) {
            expect(prompts.add(q.prompt.of(lang)), isTrue, reason: q.id);
            expect(q.context!.body.of(lang), isNotEmpty);
            expect(q.options.map((o) => o.of(lang)).toSet(), hasLength(4));
            expect(q.options[q.correctIndex].of(lang), isNotEmpty);
            expect(q.explanation.of(lang), isNotEmpty);
          }
        }
        expect(prompts, hasLength(240));
      }
    },
  );
  test(
    '48 bilingual topics retain five case questions and add two exercises',
    () async {
      final course = await ContentRepository.load();
      expect(course.historyCases, hasLength(48));
      for (final kk in [true, false]) {
        final topics = (await historyBook(course, kk))['items'] as List;
        expect(topics, hasLength(48));
        final used = <String>{};
        for (final topic in topics) {
          final quiz = topic['quiz'] as List;
          expect(quiz.length, greaterThanOrEqualTo(10));
          final caseQuestions = quiz.sublist(quiz.length - 7, quiz.length - 2);
          for (final q in quiz.skip(quiz.length - 2)) {
            expect(q['practice'], true);
            expect(q['options'], contains(q['correct']));
            expect(q['passage'], topic['caseBody']);
            expect(
              course.byQuestion[q['contextId']]!.historyTopic,
              topic['number'],
            );
          }
          expect(caseQuestions.map((q) => q['prompt']).toSet(), hasLength(5));
          for (final q in caseQuestions) {
            expect(used.add(q['contextId']), isTrue);
            expect(q['passage'], topic['caseBody']);
            expect(q['options'], contains(q['correct']));
          }
        }
        expect(used, hasLength(240));
      }
    },
  );
  test(
    'Mock samples ten standalone and two intact unseen history cases',
    () async {
      final course = await ContentRepository.load();
      final seen = <String>{};
      for (var attempt = 0; attempt < 24; attempt++) {
        final qs = await course.questions(course.mock(seen, {'history'}));
        expect(qs, hasLength(20));
        for (final q in qs.take(10)) {
          expect(seen.add(q.id), isTrue);
        }
        expect(qs.take(10).every((q) => q.context == null), isTrue);
        for (final pos in [10, 15]) {
          final block = qs.sublist(pos, pos + 5);
          expect(block.map((q) => q.context!.body.kk).toSet(), hasLength(1));
          for (final q in block) {
            expect(seen.add(q.id), isTrue);
          }
        }
      }
    },
  );
  test(
    'History topics use matching course questions in both languages',
    () async {
      final course = await ContentRepository.load();
      for (final kk in [true, false]) {
        final topics = await courseHistoryTopics(course.lessons, kk);
        expect(topics, hasLength(14));
        expect(
          topics.last['chapter'],
          kk ? 'Тәуелсіз Қазақстан' : 'Независимый Казахстан',
        );
        final ids = <String>{};
        for (final topic in topics) {
          expect(topic['quiz'], hasLength(greaterThanOrEqualTo(3)));
          expect(topic['answer'], isNotEmpty);
          for (final q in topic['quiz']) {
            expect(ids.add(q['contextId']), isTrue);
            expect(q['options'], contains(q['correct']));
          }
        }
        expect(
          ids,
          containsAll(
            course
                .subjectIds('history')
                .where((id) => id.startsWith('his-') && id != 'his-6'),
          ),
        );
      }
    },
  );
}
