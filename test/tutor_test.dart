import 'package:ent_quest_app/services/barys_tutor.dart';
import 'package:ent_quest_app/widgets/tutor_button.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const task = TutorTask(
    subject: 'math',
    id: 'math-1',
    prompt: 'Скидки',
    lang: 'ru',
  );
  test('Intent matching and answer boundary', () {
    expect(TutorIntent.classify('дай ответ'), HelpKind.review);
    expect(TutorIntent.classify('мысал'), HelpKind.example);
    expect(TutorIntent.classify('напиши код игры'), isNull);
    expect(task.reply(HelpKind.review), task.locked);
    expect(task.reply(HelpKind.example), contains('10%'));
    const other = TutorTask(
      subject: 'music',
      id: 'his-1',
      prompt: '',
      lang: 'ru',
      correct: 'secret',
    );
    for (final k in HelpKind.values) {
      expect(other.reply(k), other.limit);
    }
  });
  testWidgets('Mock blocks tutor, practice accepts follow-ups', (t) async {
    final c = QadamController(supabase: SupabaseService());
    addTearDown(c.dispose);
    Widget host() => MaterialApp(
      theme: buildQadamTheme(Brightness.light),
      home: Scaffold(body: TutorButton(c, task)),
    );
    c.setMockExamActive(true);
    await t.pumpWidget(host());
    expect(find.text('Помощь Барыса'), findsNothing);
    c.setMockExamActive(false);
    await t.pumpWidget(host());
    await t.tap(find.text('Помощь Барыса'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text(task.reply(HelpKind.hint)), findsOneWidget);
    await t.enterText(find.byType(TextField), 'дай ответ');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pump();
    expect(find.text(task.locked), findsOneWidget);
    c.setMockExamActive(true);
    await t.pump();
    expect(find.byType(TextField), findsNothing);
    expect(find.text(task.reply(HelpKind.hint)), findsNothing);
    expect(
      find.text('Помощь будет доступна после пробного ЕНТ.'),
      findsOneWidget,
    );
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Help stays beside the action and collapses on narrow screens', (
    t,
  ) async {
    final c = QadamController(supabase: SupabaseService());
    addTearDown(c.dispose);
    Widget host(double width) => MaterialApp(
      theme: buildQadamTheme(Brightness.light),
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: TutorButton(c, task).beside(const Text('Check')),
        ),
      ),
    );
    await t.pumpWidget(host(358));
    expect(find.text('Помощь'), findsOneWidget);
    expect(
      t.getCenter(find.text('Помощь')).dx,
      lessThan(t.getCenter(find.text('Check')).dx),
    );
    await t.pumpWidget(host(288));
    expect(find.text('Помощь'), findsNothing);
    expect(find.byTooltip('Помощь Барыса'), findsOneWidget);
    c.setMockExamActive(true);
    await t.pumpWidget(host(358));
    expect(find.byTooltip('Помощь Барыса'), findsNothing);
    expect(find.text('Check'), findsOneWidget);
  });
}
