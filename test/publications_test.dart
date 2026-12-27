import 'package:ent_quest_app/data/publications.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Studio changes text, media and attached questions without losing lesson order',
    () async {
      final base = await ContentRepository.load();
      final s = base.sections.first;
      final lesson = s.lessons.first;
      final items = await lesson.rawQuestions();
      final q = {...items.first as Json, 'id': 'test-new'};
      final body = {
        'section': s.id,
        'title': {'ru': 'Новое название'},
        'media': {
          'ru': {'description': 'Новый текст'},
        },
        'questions': [q],
      };
      final edited = await Publications.bundle({lesson.id: body});
      expect(edited.lessons.first.title.ru, 'Новое название');
      expect(edited.lessons.first.media['ru']['description'], 'Новый текст');
      expect((await edited.questions(['test-new'])).single.id, 'test-new');
      expect(edited.byQuestion.containsKey(lesson.ids.first), false);
      final extra = await Publications.bundle({'course-new': body});
      expect(extra.sections.first.lessons.last.id, 'course-new');
      expect(extra.byQuestion.length, base.byQuestion.length + 1);
      final removed = await Publications.bundle({
        'course-new': {'hidden': true, 'section': s.id},
      });
      expect(removed.byQuestion.containsKey('test-new'), isFalse);
    },
  );
  test(
    'Last course cannot disappear and tests cannot cross subjects',
    () async {
      final catalog = await ContentRepository.load();
      final s = catalog.sections.first;
      final wrong = {
        ...((await s.lessons.first.rawQuestions()).first as Map),
        'subject': 'other',
      };
      await expectLater(
        Publications.bundle({
          'abc': {
            'section': s.id,
            'questions': [wrong],
          },
        }),
        throwsFormatException,
      );
      await expectLater(
        Publications.bundle({
          for (final section in catalog.forSubject('history'))
            for (final l in section.lessons)
              l.id: {'section': section.id, 'hidden': true},
        }),
        throwsFormatException,
      );
    },
  );
}
