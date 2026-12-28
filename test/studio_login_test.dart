import 'package:ent_quest_app/admin/studio_language.dart';
import 'package:ent_quest_app/admin/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [320.0, 850.0, 1440.0]) {
    testWidgets('Studio login providers at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 650);
      addTearDown(tester.view.reset);
      final events = <String>[];
      await tester.pumpWidget(
        StudioLanguage(
          child: MaterialApp(
            home: StudioSignIn(
              google: () => events.add('google'),
              apple: () => events.add('apple'),
            ),
          ),
        ),
      );
      for (final name in ['Google', 'Apple ID']) {
        final button = find.text('Войти через $name');
        await tester.ensureVisible(button);
        await tester.tap(button);
      }
      expect(events, ['google', 'apple']);
      await tester.ensureVisible(find.byType(StudioLanguageButton));
      await tester.tap(find.byType(StudioLanguageButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Қазақша'));
      await tester.pumpAndSettle();
      expect(find.text('Google арқылы кіру'), findsOneWidget);
      expect(find.text('Apple ID арқылы кіру'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
