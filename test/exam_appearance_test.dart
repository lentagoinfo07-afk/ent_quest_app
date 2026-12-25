import 'package:ent_quest_app/screens/exam_screen.dart';
import 'package:ent_quest_app/screens/history5_screen.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/widgets/option_button.dart';
import 'package:ent_quest_app/widgets/tactile_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Test cards and nested practice controls stay flat', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 888);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final controller = QadamController(supabase: SupabaseService());
    addTearDown(controller.dispose);
    await t.runAsync(controller.init);
    controller.lang = 'kk';

    // Load the real files before starting the timed practice in fake time.
    final data = <String, ByteData>{};
    await t.runAsync(() async {
      for (final path in [
        'assets/data/history5_kk.json',
        for (final ref in controller.content!.lessons)
          'assets/data/course/${ref.id}.json',
      ]) {
        data[path] = await rootBundle.load(path);
      }
    });
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final path = const StringCodec().decodeMessage(message);
      if (data.containsKey(path)) return data[path];
      return messenger.delegate.send('flutter/assets', message);
    });

    Future<void> tap(Finder target) async {
      await t.ensureVisible(target);
      await t.pump();
      await t.tap(target);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    void expectFlat() {
      final buttons = find.byType(TactileButton);
      expect(buttons, findsWidgets);
      for (final box in t.widgetList<AnimatedContainer>(
        find.descendant(of: buttons, matching: find.byType(AnimatedContainer)),
      )) {
        expect(box.padding, EdgeInsets.zero);
        expect(box.margin, EdgeInsets.zero);
      }
      for (final box in t.widgetList<DecoratedBox>(find.byType(DecoratedBox))) {
        final decoration = box.decoration;
        if (decoration is BoxDecoration) {
          expect(decoration.boxShadow, anyOf(isNull, isEmpty));
        }
      }
    }

    await t.pumpWidget(
      MaterialApp(
        theme: buildQadamTheme(Brightness.light),
        home: Scaffold(body: ExamScreen(controller: controller)),
      ),
    );
    expectFlat();
    await tap(find.byIcon(Icons.unfold_more_rounded));
    expect(t.widget<BottomSheet>(find.byType(BottomSheet)).elevation, 0);
    expectFlat();
    Navigator.of(t.element(find.byType(BottomSheet))).pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await tap(find.text('5-сынып · Қазақстан тарихы'));
    await t.pump();
    expect(find.byType(History5Screen), findsOneWidget);
    expectFlat();
    await tap(find.byType(TactileCircleNode).first);
    expect(find.byType(OptionButton), findsNWidgets(4));
    expectFlat();
    await tap(find.byType(CloseButton));
    await tap(find.byType(BackButton));
    await tap(find.text('Жылдам жаттығу'));
    await t.pump();
    expect(find.text('1/5 · 0'), findsOneWidget);
    expectFlat();
    await tap(find.byType(TactileButton).first);
    expect(find.text('1/5 · 1'), findsOneWidget);
    expectFlat();
    await tap(find.text('Аяқтау'));
    expect(t.widget<Dialog>(find.byType(Dialog)).elevation, 0);
    expectFlat();
    await tap(find.text('Тестті аяқтау'));
    expect(find.text('Тест нәтижесі'), findsOneWidget);
    expectFlat();
    await t.pumpWidget(const SizedBox());
  });
}
