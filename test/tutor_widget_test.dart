import 'dart:convert';
import 'package:ent_quest_app/main.dart';
import 'package:ent_quest_app/screens/home_screen.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/tutor/tutor_entry.dart';
import 'package:ent_quest_app/tutor/tutor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TutorApi extends SupabaseService {
  bool fail = false;
  @override
  Future<Map<String, dynamic>?> askBarys(Map<String, dynamic> request) async =>
      fail
      ? null
      : {
          'blocked': false,
          'general': request['action'] == 'general',
          'contextId': request['contextId'],
          'text': 'Gemini',
          'source': 'Qadam · § 1',
        };
}

Future<QadamController> _setup(WidgetTester t, {_TutorApi? api}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(400, 888);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({});
  // Each test uses its own fake clock and binary messenger. Do not reuse
  // futures from the previous widget test's asset bundle.
  rootBundle.clear();
  final c = QadamController(supabase: api ?? _TutorApi());
  addTearDown(c.dispose);
  final files = <String, ByteData>{};
  await t.runAsync(() async {
    await c.init();
    // Compact the same JSON so Flutter decodes it without a background
    // isolate while the widget test runs on a fake clock.
    const book = 'assets/data/history5_kk.json';
    const codec = StringCodec();
    files[book] = codec.encodeMessage(
      jsonEncode(jsonDecode(await rootBundle.loadString(book, cache: false))),
    )!;
    for (final path in [
      for (final ref in c.content!.lessons) 'assets/data/course/${ref.id}.json',
    ]) {
      files[path] = await rootBundle.load(path);
    }
  });
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (message) async {
    final path = const StringCodec().decodeMessage(message);
    if (files.containsKey(path)) return files[path];
    return messenger.delegate.send('flutter/assets', message);
  });
  c.lang = 'kk';
  c.onboardingDone = true;
  c.soundEnabled = false;
  return c;
}

Future<void> _tap(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pump();
  await t.tap(target);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('Dark tutor colors stay inside the tutor page', (t) async {
    final c = await _setup(t);
    c.themeMode = ThemeMode.dark;
    await t.pumpWidget(QadamApp(controller: c));
    await t.pump();

    const appCanvas = Color(0xFF111312);
    const tutorCanvas = Color(0xFF101716);
    final home = find.byType(HomeScreen);
    final tutor = find.byType(TutorScreen);
    final badge = find.text('AI');

    void expectAppColors(Finder page) {
      expect(t.element(page).qc.canvas, appCanvas);
      expect(t.element(badge).qc.canvas, appCanvas);
      expect(t.element(find.text('Жол')).qc.surface, const Color(0xFF191C1A));
    }

    expectAppColors(home);
    await _tap(t, find.ancestor(of: badge, matching: find.byType(InkWell)));
    expectAppColors(tutor);
    final input = find.descendant(of: tutor, matching: find.byType(TextField));
    expect(t.element(input).qc.canvas, tutorCanvas);

    await _tap(t, find.text('Жол'));
    expectAppColors(home);
    expect(tutor, findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Short screens open long quizzes at the question and restore chats',
    (t) async {
      final c = await _setup(t);
      t.view.physicalSize = const Size(360, 716);
      c.tabIndex = 2;
      c.themeMode = ThemeMode.dark;
      await t.pumpWidget(QadamApp(controller: c));
      await t.pump();
      await _tap(t, find.byIcon(Icons.calculate_rounded));
      await _tap(t, find.text('Мені тексер'));
      final quiz = c.tutorHistory.turns(c.tutorOwner).single.reply.quiz!;
      void expectPromptVisible() {
        final question = t.getRect(find.text(quiz.prompt));
        expect(
          question.top,
          greaterThan(t.getBottomLeft(find.byIcon(Icons.calculate_rounded)).dy),
        );
        expect(question.top, lessThan(t.getTopLeft(find.byType(TextField)).dy));
      }

      expectPromptVisible();
      await _tap(t, find.byTooltip('Жаңа диалог'));
      expect(find.text(quiz.prompt), findsNothing);
      await _tap(t, find.byTooltip('Диалогтар'));
      await _tap(t, find.widgetWithText(ListTile, 'Мені тексер'));
      expectPromptVisible();
      expect(c.tutorHistory.turns(c.tutorOwner), hasLength(1));
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Online chat answers general questions and checks a math answer',
    (t) async {
      final c = await _setup(t);
      await t.pumpWidget(QadamApp(controller: c));
      await t.pump();
      await _tap(
        t,
        find.ancestor(of: find.text('AI'), matching: find.byType(InkWell)),
      );
      expect(c.tabIndex, 2);
      expect(find.byType(TutorScreen), findsOneWidget);

      await t.enterText(find.byType(TextField), 'Напиши код игры');
      await _tap(t, find.byTooltip('Жіберу'));
      expect(c.tutorHistory.turns(c.tutorOwner).single.reply.text, 'Gemini');
      expect(
        t.widget<SelectableText>(find.byType(SelectableText)).data,
        'Gemini',
      );

      await _tap(t, find.byIcon(Icons.calculate_rounded));
      await _tap(t, find.text('Мені тексер'));
      final turn = c.tutorHistory.turns(c.tutorOwner).last;
      expect(turn.subject, 'math');
      final quiz = turn.reply.quiz!;
      expect(find.text(quiz.prompt), findsOneWidget);
      await _tap(t, find.text(quiz.options[quiz.correctIndex]));
      expect(turn.selected, quiz.correctIndex);
      expect(find.text('Дұрыс!'), findsOneWidget);
      expect(find.text(quiz.explanation), findsOneWidget);
      final ids = {turn.reply.contextId};
      final lesson = c.content!.byQuestion[turn.reply.contextId]!;
      final count = lesson.ids.take(3).length;
      expect(count, greaterThanOrEqualTo(2));
      expect(quiz.round!.ids, hasLength(count));
      expect(lesson.ids, containsAll(quiz.round!.ids));
      for (var i = 1; i < count; i++) {
        await _tap(t, find.widgetWithText(TextButton, 'Келесі сұрақ'));
        final next = c.tutorHistory.turns(c.tutorOwner).last;
        expect(next.subject, 'math');
        expect(ids.add(next.reply.contextId), isTrue);
        final item = next.reply.quiz!;
        expect(item.round!.index, i);
        final choice =
            (item.correctIndex + (i == 1 ? 1 : 0)) % item.options.length;
        await _tap(t, find.text(item.options[choice]).last);
      }
      expect(find.text('Нәтиже · ${count - 1} / $count'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Келесі сұрақ'), findsNothing);
      expect(c.answeredToday, 0);

      c.setMockExamActive(true);
      await t.pump();
      expect(find.text('Сынама ҰБТ жүріп жатыр'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(quiz.explanation), findsNothing);
      await _tap(t, find.text('Тестке оралу'));
      expect(c.tabIndex, 1);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Paragraph button respects the lock and opens matching material',
    (t) async {
      final c = await _setup(t);
      c.setMockExamActive(true);
      await t.pumpWidget(
        MaterialApp(
          theme: buildQadamTheme(Brightness.light),
          home: Scaffold(
            body: AskBarysButton(
              controller: c,
              subject: 'history',
              contextId: 'h5:1',
            ),
          ),
        ),
      );
      await _tap(t, find.text('ҰБТ-дан кейін'));
      expect(find.byType(TutorScreen), findsNothing);
      c.setMockExamActive(false);
      await t.pump();
      await _tap(t, find.text('Барыстан сұра'));
      expect(find.byType(TutorScreen), findsOneWidget);
      final reply = c.tutorHistory.turns(c.tutorOwner).single.reply;
      expect(reply.blocked, isFalse);
      expect(reply.contextId, startsWith('h5:1'));
      expect(reply.source, contains('§ 1'));
      expect(find.text(reply.topic!), findsOneWidget);
      expect(find.text(reply.source!), findsNothing);
      await _tap(t, find.text('Дереккөз'));
      expect(find.text(reply.source!), findsOneWidget);
      await _tap(t, find.text('Тағы'));
      expect(find.text('Қысқаша конспект'), findsOneWidget);
      await _tap(t, find.text('Қысқаша конспект'));
      expect(
        c.tutorHistory.turns(c.tutorOwner).last.reply.contextId,
        startsWith('h5:1'),
      );
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Topic picker opens before the first explanation', (t) async {
    final api = _TutorApi()..fail = true;
    final c = await _setup(t, api: api);
    c.tabIndex = 2;
    await t.pumpWidget(QadamApp(controller: c));
    await t.pump();
    await _tap(t, find.text('Түсіндір'));
    expect(c.tutorHistory.turns(c.tutorOwner), isEmpty);
    await _tap(t, find.byType(ListTile).first);
    expect(c.tutorHistory.turns(c.tutorOwner), isEmpty);
    api.fail = false;
    await _tap(t, find.text('Қайталау'));
    final reply = c.tutorHistory.turns(c.tutorOwner).single.reply;
    expect(
      t.widget<SelectableText>(find.byType(SelectableText)).data,
      reply.text,
    );
    await t.pumpWidget(const SizedBox());
  });
}
