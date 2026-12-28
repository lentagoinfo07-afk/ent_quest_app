import 'package:ent_quest_app/admin/motivation_editor.dart';
import 'package:ent_quest_app/data/motivation.dart';
import 'package:ent_quest_app/widgets/motivation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Edit one translation, block blanks and preserve the others', (
    t,
  ) async {
    Motivation? result;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MotivationEditor(
            value: Motivation.initial,
            save: (value) async {
              result = value;
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ChoiceChip, 'Қазақша'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '  ');
    await t.tap(find.text('Опубликовать'));
    await t.pumpAndSettle();
    expect(result, isNull);
    await t.enterText(find.byType(TextField), 'Әр қадам маңызды.');
    await t.pump();
    expect(
      find.descendant(
        of: find.byType(MotivationCard),
        matching: find.text('Әр қадам маңызды.'),
      ),
      findsOneWidget,
    );
    await t.tap(find.text('Опубликовать'));
    await t.pumpAndSettle();
    expect(result!.kk, 'Әр қадам маңызды.');
    expect(result!.ru, Motivation.initial.ru);
    expect(result!.en, Motivation.initial.en);
  });
  testWidgets('Card fits a narrow screen with large text', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 280,
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
                child: MotivationCard(
                  text: 'А' * 180,
                  color: Colors.orange,
                  lang: 'kk',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Бүгінгі ой'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
