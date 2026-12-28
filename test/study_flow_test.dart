import 'package:ent_quest_app/data/repository.dart';
import 'package:ent_quest_app/screens/access.dart';
import 'package:ent_quest_app/screens/study.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Seven subject combinations preserve quotas and unique questions',
    () async {
      final course = await ContentRepository.load();
      for (int mask = 1; mask < 8; mask++) {
        final selected = {
          for (int i = 0; i < 3; i++)
            if (mask & (1 << i) != 0) course.subjects[i].id,
        };
        final ids = course.mock({}, selected);
        expect(ids.toSet().length, ids.length);
        final questions = await course.questions(ids);
        for (final s in course.subjects) {
          expect(
            questions.where((q) => q.subject == s.id).length,
            selected.contains(s.id) ? s.entPoints : 0,
          );
        }
      }
    },
  );
  testWidgets('Login and demo profile fit a phone', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      Access(
        service: SupabaseService(),
        app: (_) => const SizedBox(key: Key('ok')),
      ),
    );
    expect(find.text('Войти через Google'), findsOneWidget);
    expect(find.text('Войти через Apple ID'), findsOneWidget);
    if (const bool.fromEnvironment('QADAM_DEMO')) {
      final demo = find.text('Открыть демоверсию');
      await t.ensureVisible(demo);
      await t.tap(demo);
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await t.pump();
      expect(find.text('Личные данные'), findsOneWidget);
      expect(find.text('Класс'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
      await t.ensureVisible(find.text('Алматы'));
      await t.tap(find.text('Алматы'));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Поиск города'), findsOneWidget);
      await t.enterText(find.byType(TextField).last, 'Өскемен');
      await t.pump();
      await t.tap(find.text('Усть-Каменогорск'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
      expect(find.text('Усть-Каменогорск'), findsOneWidget);
      await t.ensureVisible(find.text('Продолжить'));
      await t.pump();
      await t.tap(find.text('Продолжить'));
      await t.pump();
      expect(find.byKey(const Key('ok')), findsOneWidget);
    } else {
      expect(find.text('Открыть демоверсию'), findsNothing);
    }
  });
  testWidgets('A chapter opens its own quiz without a video', (t) async {
    final course = await t.runAsync(ContentRepository.load);
    final ref = course!.lessons.first;
    final l = await t.runAsync(ref.load);
    final c = QadamController(supabase: SupabaseService());
    addTearDown(c.dispose);
    await t.pumpWidget(
      MaterialApp(
        theme: buildQadamTheme(Brightness.light),
        home: Study(
          lesson: l!,
          c: c,
          media: const {
            'ru': {'description': 'Описание главы'},
          },
          quiz: const Scaffold(body: Text('quiz')),
        ),
      ),
    );
    expect(find.text('Описание главы'), findsOneWidget);
    final start = find.textContaining('Тест по уроку');
    await t.drag(find.byType(ListView), const Offset(0, -450));
    await t.pumpAndSettle();
    await t.ensureVisible(start);
    await t.pump();
    await t.tap(start);
    await t.pumpAndSettle();
    expect(find.text('quiz'), findsOneWidget);
  });
}
