import 'dart:convert';
import 'package:ent_quest_app/data/models.dart';
import 'package:ent_quest_app/widgets/question_card.dart';
import 'package:ent_quest_app/screens/exam_screen.dart';
import 'package:ent_quest_app/screens/history5_screen.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/tutor/tutor_engine.dart';
import 'package:ent_quest_app/tutor/tutor_entry.dart';
import 'package:ent_quest_app/tutor/tutor_models.dart';
import 'package:ent_quest_app/widgets/option_button.dart';
import 'package:ent_quest_app/widgets/tactile_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<QadamController> _mountExam(
  WidgetTester t, {
  bool failLessons = false,
}) async {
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
    // Compact the same JSON so Flutter decodes it without a background
    // isolate while the widget test runs on a fake clock.
    const book = 'assets/data/history5_kk.json';
    const codec = StringCodec();
    data[book] = codec.encodeMessage(
      jsonEncode(jsonDecode(await rootBundle.loadString(book, cache: false))),
    )!;
    for (final path in [
      for (final ref in controller.content!.lessons)
        'assets/data/course/${ref.id}.json',
    ]) {
      data[path] = await rootBundle.load(path);
    }
  });
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (message) async {
    final path = const StringCodec().decodeMessage(message);
    if (failLessons && path?.startsWith('assets/data/course/') == true) {
      return null;
    }
    if (data.containsKey(path)) return data[path];
    return messenger.delegate.send('flutter/assets', message);
  });

  await t.pumpWidget(
    MaterialApp(
      theme: buildQadamTheme(Brightness.light),
      home: Scaffold(body: ExamScreen(controller: controller)),
    ),
  );
  return controller;
}

Future<void> _tap(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pump();
  await t.tap(target);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('Test cards and nested practice controls stay flat', (t) async {
    final controller = await _mountExam(t);
    expect(find.text('undefined'), findsNothing);
    expect(find.text('20'), findsWidgets);
    expect(find.text('10'), findsAtLeastNWidgets(2));
    Future<void> tap(Finder target) => _tap(t, target);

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

    expectFlat();
    await tap(find.byIcon(Icons.unfold_more_rounded));
    expect(t.widget<BottomSheet>(find.byType(BottomSheet)).elevation, 0);
    expectFlat();
    Navigator.of(t.element(find.byType(BottomSheet))).pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await tap(find.text('Қазақстан тарихы тақырыптары'));
    await t.pump();
    expect(find.byType(History5Screen), findsOneWidget);
    expectFlat();
    await tap(find.byType(TactileCircleNode).first);
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(find.text('1-сабақ'), findsOneWidget);
    expect(
      t.widget<AskBarysButton>(find.byType(AskBarysButton)).subject,
      'history',
    );
    expect(find.textContaining('§'), findsNothing);
    expect(find.byType(OptionButton), findsNWidgets(4));
    await tap(find.byType(OptionButton).first);
    await tap(find.text('Тексеру'));
    final answers = t.widgetList<OptionButton>(find.byType(OptionButton));
    expect(answers.where((option) => option.isCorrectAnswer), hasLength(1));
    expect(answers.every((option) => option.onTap == null), isTrue);
    await tap(find.text('Келесі'));
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(
      t
          .widgetList<OptionButton>(find.byType(OptionButton))
          .every((o) => !o.selected),
      isTrue,
    );
    expectFlat();
    await tap(find.byType(CloseButton));
    await tap(find.byType(BackButton));
    await tap(find.text('Жылдам жаттығу'));
    await t.pump();
    expect(find.text('1/5 · 0'), findsOneWidget);
    expect(find.byType(AskBarysButton), findsOneWidget);
    expect(controller.mockExamActive, isFalse);
    expectFlat();
    await tap(find.byType(OptionButton).first);
    expect(find.text('1/5 · 1'), findsOneWidget);
    expectFlat();
    await tap(find.text('Аяқтау'));
    expect(t.widget<Dialog>(find.byType(Dialog)).elevation, 0);
    expectFlat();
    await tap(find.text('Тестті аяқтау'));
    expect(find.text('Тест нәтижесі'), findsOneWidget);
    expect(controller.mockExamActive, isFalse);
    expectFlat();
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Mock locks Barys until submission, then allows error review', (
    t,
  ) async {
    final controller = await _mountExam(t);
    Future<void> tap(String label) => _tap(t, find.text(label));
    await tap('Тестті бастау');
    await t.pump();
    expect(find.text('1/40 · 0'), findsOneWidget);
    expect(controller.mockExamActive, isTrue);
    expect(find.byType(AskBarysButton), findsNothing);
    final reply = await TutorEngine(controller).answer(
      subject: 'history',
      lang: 'kk',
      action: TutorAction.explain,
      contextId: 'h5:1',
    );
    expect(reply.blocked, isTrue);
    await tap('Аяқтау');
    await tap('Жалғастыру');
    expect(controller.mockExamActive, isTrue);
    await tap('Аяқтау');
    await tap('Тестті аяқтау');
    expect(controller.mockExamActive, isFalse);
    final restored = ExamResult.fromJson(controller.lastExamResult!.toJson());
    expect(restored.subjectTotals, {'history': 20, 'math': 10, 'reading': 10});
    expect(restored.subjectSkipped, restored.subjectTotals);
    for (final id in restored.subjectTotals.keys) {
      expect(restored.incorrectFor(id), 0);
    }
    expect(find.text('Пәндер бойынша'), findsOneWidget);
    await tap('Жауаптарды талдау');
    expect(find.byType(AskBarysButton), findsNWidgets(40));
    await tap('Қайта тапсыру');
    expect(controller.mockExamActive, isTrue);
    await t.pumpWidget(const SizedBox());
    expect(controller.mockExamActive, isFalse);
  });

  testWidgets('Failed mock load releases Barys', (t) async {
    final controller = await _mountExam(t, failLessons: true);
    await _tap(t, find.text('Тестті бастау'));
    await t.pump();
    expect(find.text('Сұрақтар жүктелмеді'), findsOneWidget);
    expect(controller.mockExamActive, isFalse);
    await t.pumpWidget(const SizedBox());
  });
}
