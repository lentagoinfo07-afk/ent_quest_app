import 'package:flutter/material.dart';
import 'package:ent_quest_app/widgets/question_card.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentBundle course;
  setUpAll(() async {
    course = await ContentRepository.load();
  });

  testWidgets('Reading passages reopen on demand and reset for each question', (
    t,
  ) async {
    final lesson = await t.runAsync(
      course.byQuestion['reading-topic-7-q1']!.load,
    );
    final passage = lesson!.questions.first.context!;
    final title = passage.title.kk, body = passage.body.kk;
    Widget page(bool open) => MaterialApp(
      theme: buildQadamTheme(Brightness.light),
      home: Scaffold(
        body: SingleChildScrollView(
          child: ReadingPassage(
            key: ValueKey(open),
            title: title,
            body: body,
            open: open,
          ),
        ),
      ),
    );
    await t.pumpWidget(page(true));
    expect(find.text(body), findsOneWidget);
    await t.pumpWidget(page(false));
    expect(find.text(body), findsNothing);
    await t.tap(find.text(title));
    await t.pumpAndSettle();
    expect(find.text(body), findsOneWidget);
  });

  void checkDifficulty(List<String> ids) {
    final levels = ids.map((id) {
      final ref = course.byQuestion[id]!;
      return ref.levels[ref.ids.indexOf(id)];
    }).toList()..sort();
    expect(levels.join(), 'AAAAABBBCC');
  }

  test('Math uses all 120 items before recycling a completed question', () {
    final seen = <String>{};
    for (var attempt = 0; attempt < 12; attempt++) {
      final ids = course.mock(seen, {'math'});
      expect(ids.toSet(), hasLength(10));
      checkDifficulty(ids);
      expect(
        ids.map((id) {
          final l = course.byQuestion[id]!;
          return l.domains[l.ids.indexOf(id)];
        }).toSet(),
        {'1', '2', '3', '4'},
      );
      expect(ids.where(seen.contains), isEmpty);
      seen.addAll(ids);
    }
    expect(seen, course.subjectIds('math').toSet());
  });

  test(
    'Four complete reading exams cover 12 original texts in each language',
    () async {
      final seen = <String>{};
      final texts = <String>{};
      for (var attempt = 0; attempt < 4; attempt++) {
        final ids = course.mock(seen, {'reading'});
        checkDifficulty(ids);
        expect(ids.where(seen.contains), isEmpty);
        seen.addAll(ids);
        final qs = await course.questions(ids);
        expect(qs.length, 10);
        for (final (start, count, min, max) in [
          (0, 2, 60, 100),
          (2, 3, 100, 150),
          (5, 5, 150, 350),
        ]) {
          for (final lang in ['kk', 'ru', 'en']) {
            final group = qs.sublist(start, start + count);
            final body = group
                .map((q) => q.context!.body.of(lang))
                .toSet()
                .single;
            expect(texts.add(body), isTrue);
            expect(
              body.trim().split(RegExp(r'\s+')).length,
              inInclusiveRange(min, max),
            );
            expect(
              group.map((q) => q.prompt.of(lang)).toSet(),
              hasLength(count),
            );
          }
        }
      }
      expect(texts, hasLength(36));
      expect(seen, hasLength(40));
    },
  );

  test('New math answer keys agree with independent calculations', () async {
    final keys = <num>[
      3 * 12 - 7,
      11 - 6,
      40 / 5,
      90 * 2 / 3 / 4,
      30 ~/ 5,
      (900 - 150) / 3,
      (40 - 8) / 2,
      (1480 - 400) / 90,
      (40 - 28) / 2,
      (40000 - 30200) / 700,
      90 / 360 * 100,
      2 * 8,
      600 * 35 / 100,
      28 * 360 / 80,
      24 / 60 * 100,
      38,
      9 + 4,
      25 - 17,
      7,
      5 + 12 + 12 - 12,
      18 + 14 - 6,
      30 - 19,
      20 - 8,
      24 + 19 - 36,
      2 * 41 - 59,
      4 * 3,
      3 * 2,
      5 * 4,
      6 * 5 / 2,
      [
        for (var n = 100; n < 400; n += 2)
          if (RegExp(r'^[0-3]{3}$').hasMatch('$n') &&
              '$n'.split('').toSet().length == 3)
            n,
      ].length,
      3 + 7 + 5,
      15,
      8 + 6,
      8 + 10 + 12,
      [
        for (var n = 0; n < 20; n++)
          if ((22 + 4 * n) / (5 + n) == 4.2) n,
      ].single,
      500 + 600,
      45 - 24,
      1000 / 10,
      600 + 3 * 250,
      4500 ~/ 600 + 1,
      25 + 6,
      3 * 16,
      18 / 3,
      16 + 22,
      6 * (500 + 1500) / 2,
      64 - 9,
      6 * 5,
      12 * 7 / 2,
      12 * 8 - 60,
      40 + 6,
      4 * 4,
      6 * 25,
      2 * (12 + 18 + 24),
      40 + 6 * 13,
      2 * (27 + 27 + 9),
      7 * 100 / 100,
      400 / 50,
      3 * 3,
      6 * 4,
      250 * 8 / 1000,
    ];
    final ids = [
      for (var i = 11; i <= 22; i++)
        for (var j = 1; j <= 5; j++) 'math-topic-$i-q$j',
    ];
    final qs = await course.questions(ids);
    expect(qs, hasLength(keys.length));
    for (final (i, q) in qs.indexed) {
      for (final lang in ['kk', 'ru', 'en']) {
        final value = q.options[q.correctIndex].of(lang).replaceAll('%', '');
        expect(num.parse(value), keys[i], reason: q.id);
      }
    }
  });
}
