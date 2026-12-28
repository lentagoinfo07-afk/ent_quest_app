import 'package:ent_quest_app/data/alerts.dart';
import 'package:ent_quest_app/data/repository.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/theme/qadam_theme.dart';
import 'package:ent_quest_app/widgets/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late QadamController c;
  final now = DateTime(2026, 12, 28);
  List<QadamAlert> feed() => personalAlerts(c, now);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    c = QadamController(supabase: SupabaseService())..lang = 'kk';
  });
  tearDown(() => c.dispose());
  test(
    'Daily reminder becomes goal, then disappears. Exam uses calendar days',
    () {
      expect(feed().single.id, startsWith('daily-'));
      c.dailyAnswers['2026-12-28'] = 2;
      expect(feed().single.text, contains('3 сұрақ'));
      c.dailyAnswers['2026-12-28'] = 5;
      expect(feed(), isEmpty);
      c.examDate = '2027-01-27';
      expect(feed().single.text, contains('30 күн'));
      c.examDate = '2026-12-27';
      expect(feed(), isEmpty);
    },
  );
  test('Weekly volume, milestone, actual refill and weak topic', () {
    c.dailyAnswers.addAll({'2026-12-28': 112, '2026-12-21': 100});
    c.restoredAt = now.toIso8601String();
    c.mistakes = ['a', 'b'];
    c.content = ContentBundle([], [
      CourseSection({
        'id': 's',
        'subject': 'math',
        'title': <String, dynamic>{},
        'lessons': [
          {
            'id': 'm',
            'ids': ['a', 'b'],
            'title': {'kk': 'Пайыз'},
          },
        ],
      }),
    ], []);
    expect(
      feed().map((a) => a.icon),
      containsAll(['❤️', '🏆', '📊', '❌', '🐆']),
    );
    expect(feed().firstWhere((a) => a.icon == '📊').text, contains('+12%'));
    expect(feed().firstWhere((a) => a.icon == '🐆').text, contains('Пайыз'));
    c.hearts = 4;
    c.mistakes.removeLast();
    expect(feed().any((a) => a.icon == '❤️' || a.icon == '🐆'), false);
  });
  test('Only changed translations produce an alert', () {
    final row = {
      'id': 5,
      'kind': 'motivation',
      'kk': 'Жарайсың',
      'created_at': now.toIso8601String(),
    };
    expect(QadamAlert.fromRow(row, 'ru'), isNull);
    expect(QadamAlert.fromRow(row, 'kk')!.title, 'Бүгінгі сөз');
  });
  testWidgets('Bell opens and mark-all persists after reopening', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Widget app() => MaterialApp(
      theme: buildQadamTheme(Brightness.light),
      home: Scaffold(body: NotificationBell(controller: c)),
    );
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    await t.tap(find.byIcon(Icons.notifications_none_rounded));
    await t.pumpAndSettle();
    expect(find.text('Хабарламалар'), findsOneWidget);
    await t.tap(find.byIcon(Icons.done_all_rounded));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
