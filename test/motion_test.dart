import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ent_quest_app/widgets/barys_mascot.dart';
import 'package:ent_quest_app/widgets/motion.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildQadamTheme(Brightness.light),
  home: Scaffold(body: Center(child: child)),
);
void main() {
  testWidgets('Barys reacts, rests and wakes', (t) async {
    await t.pumpWidget(host(const BarysMascot(mood: BarysMood.greeting)));
    Finder pose(BarysMood m) => find.image(AssetImage(BarysMascot.assetFor(m)));
    await t.tap(find.byType(BarysMascot));
    await t.pump();
    expect(pose(BarysMood.celebrating), findsOneWidget);
    await t.pump(const Duration(seconds: 46));
    expect(pose(BarysMood.sleeping), findsOneWidget);
    await t.tapAt(const Offset(20, 20));
    await t.pump();
    expect(pose(BarysMood.greeting), findsWidgets);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Greeting waves and respects reduced motion', (t) async {
    const mascot = BarysMascot(mood: BarysMood.greeting, size: 96);
    await t.pumpWidget(host(mascot));
    final layers = find.descendant(
      of: find.byType(BarysMascot),
      matching: find.byType(ClipPath),
    );
    expect(layers, findsNWidgets(4));
    final start = t.getTopLeft(layers.at(1));
    await t.pump(const Duration(milliseconds: 430));
    expect((t.getTopLeft(layers.at(1)) - start).distance, greaterThan(5));
    await t.pumpWidget(
      host(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: mascot,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(layers, findsNothing);
    expect(
      find.image(AssetImage(BarysMascot.assetFor(BarysMood.greeting))),
      findsOneWidget,
    );
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Loss splits heart and unlock ends on play', (t) async {
    Widget state(int n) => host(
      Row(
        children: [
          LifeGlyph(count: n),
          LessonGlyph(open: n == 4, done: false),
        ],
      ),
    );
    await t.pumpWidget(state(5));
    await t.pumpWidget(state(4));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.lock_open_rounded), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });
}
