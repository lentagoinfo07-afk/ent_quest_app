import 'package:ent_quest_app/tutor/tutor_entry.dart';
import 'package:ent_quest_app/screens/lesson_screen.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/widgets/lesson_runner.dart';
import 'package:ent_quest_app/widgets/option_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Retrying a mistake preserves the original lesson score and allows a full restart',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 740);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});
      final c = QadamController(supabase: SupabaseService());
      addTearDown(c.dispose);
      await t.runAsync(c.init);
      c.lang = 'kk';
      c.setSubject('math');
      final ref = c.content!.lessons.firstWhere((l) => l.id == 'math-topic-1');
      final lesson = (await t.runAsync(ref.load))!;
      await t.pumpWidget(
        MaterialApp(
          theme: buildQadamTheme(Brightness.light),
          home: LessonScreen(controller: c, lesson: lesson),
        ),
      );
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
      }

      Future<void> answer(bool right, bool last) async {
        final q = t.widget<LessonRunner>(find.byType(LessonRunner)).question;
        final help = t.widget<AskBarysButton>(find.byType(AskBarysButton));
        expect(help.subject, q.subject);
        expect(help.contextId, q.id);
        expect(help.hintOnly, isTrue);
        await tap(find.byType(AskBarysButton));
        expect(find.text('Барыстың кеңесі'), findsOneWidget);
        expect(find.text(q.explanation.kk), findsNothing);
        await tap(find.text('Сұраққа оралу'));
        await tap(
          find.byType(OptionButton).at((q.correctIndex + (right ? 0 : 1)) % 4),
        );
        expect(
          t.widget<AskBarysButton>(find.byType(AskBarysButton)).hintOnly,
          isTrue,
        );
        await tap(find.text('Тексеру'));
        expect(
          t.widget<AskBarysButton>(find.byType(AskBarysButton)).hintOnly,
          isFalse,
        );
        expect(find.text(q.explanation.kk), findsOneWidget);
        await tap(find.text(last ? 'Нәтижені көру' : 'Келесі'));
      }

      await answer(false, false);
      for (var i = 1; i < lesson.questions.length - 1; i++) {
        await answer(true, false);
      }
      await answer(true, true);
      expect(find.text('80%'), findsOneWidget);
      await tap(find.text('Қателерді қайталау'));
      expect(t.widget<LessonRunner>(find.byType(LessonRunner)).total, 1);
      await answer(true, true);
      expect(find.text('100%'), findsOneWidget);
      expect(c.completedLessons[lesson.id]!.bestCorrect, 4);
      expect(c.completedLessons[lesson.id]!.total, 5);
      await tap(find.text('Тестті қайта тапсыру'));
      expect(t.widget<LessonRunner>(find.byType(LessonRunner)).total, 5);
      await t.pumpWidget(const SizedBox());
    },
  );
}
