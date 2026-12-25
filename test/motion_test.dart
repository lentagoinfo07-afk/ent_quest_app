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
