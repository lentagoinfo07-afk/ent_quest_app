import 'package:ent_quest_app/data/history_topics.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
        for (final topic in topics) {
          expect(topic['answer'], isNotEmpty);
          for (final q in topic['quiz']) {
            expect(q['options'], contains(q['correct']));
          }
        }
      }
    },
  );
}
