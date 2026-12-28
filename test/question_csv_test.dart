import 'package:flutter_test/flutter_test.dart';
import 'package:ent_quest_app/admin/question_csv.dart';

void main() {
  test('Excel CSV and quoted passage', () {
    final q = parseQuestions(
      csvTemplate(true).replaceAll(',', ';') +
          'Сұрақ;1;2;3;4;b;;Тақырып;"а;б\nв"',
      'lesson',
      'reading',
      'kk',
      kk: true,
    ).single;
    expect(q['correctIndex'], 1);
    expect(q['context']['body']['kk'], 'а;б\nв');
  });
  test('reject invalid rows', () {
    for (final row in ['Q,a,b,c,d,X', 'Q,a,A,c,d,B', 'Q,a,b']) {
      expect(
        () => parseQuestions(
          '$columns\nQ,a,b,c,d,A\n$row',
          'lesson',
          'math',
          'ru',
          kk: false,
        ),
        throwsFormatException,
      );
    }
  });
}
