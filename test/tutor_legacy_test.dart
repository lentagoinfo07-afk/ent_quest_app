import 'dart:convert';

import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/tutor/tutor_engine.dart';
import 'package:ent_quest_app/tutor/tutor_history.dart';
import 'package:ent_quest_app/tutor/tutor_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  TutorHistory fresh() {
    final history = TutorHistory();
    addTearDown(history.dispose);
    return history;
  }

  test('legacy topics import once per account and survive bad rows', () async {
    final old = jsonEncode([
      {'topic': 'p:3–4', 'q': 'Түсіндір', 'a': 'Адамның шығу тегі'},
      {'topic': 'math-lesson-2', 'q': 'Мысал', 'a': 'Аудан'},
      {'topic': 5},
    ]);
    SharedPreferences.setMockInitialValues({
      'barys.v1.alice.kk': old,
      'barys.v1.alice.kk.missed': ['3–4:0', 'math-6'],
      'barys.v1.alice.en': '{unreadable',
      'barys.v1.alice.ru': jsonEncode([
        {'topic': 'reading-lesson-2', 'q': 'Пример', 'a': 'Текст'},
      ]),
      'barys.v1.bob.kk': old,
    });
    final history = fresh();
    await Future.wait([history.load('alice'), history.load('alice')]);
    final rows = history.turns('alice');
    expect(rows.map((t) => t.reply.contextId), ['h5:3–4', 'math-6', 'read-6']);
    expect(rows.last.subject, 'reading');
    expect(rows.last.lang, 'ru');
    expect(rows.last.question, 'Пример');
    expect(rows.last.reply.text, 'Текст');
    expect(history.missed('alice', 'h5:3–4:0'), isTrue);
    expect(history.missed('alice', 'math-6'), isTrue);
    expect(history.missed('bob', 'math-6'), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('barys.v1.alice.en'), '{unreadable');
    final restored = fresh();
    await restored.load('alice');
    expect(restored.turns('alice'), hasLength(3));
    await restored.clear('alice');
    expect(prefs.getKeys().where((k) => k.contains('alice')), isEmpty);
    expect(prefs.getString('barys.v1.bob.kk'), old);
    final cleared = fresh();
    await cleared.load('alice');
    expect(cleared.turns('alice'), isEmpty);
    expect(cleared.missed('alice', 'math-6'), isFalse);
  });

  test(
    'tutor quiz corrections update weak topics without course progress',
    () async {
      SharedPreferences.setMockInitialValues({
        'barys.v1.guest.kk.missed': ['3–4:0'],
      });
      final c = QadamController(supabase: SupabaseService());
      addTearDown(c.dispose);
      await c.init();
      final history = c.tutorHistory;
      await history.load(c.tutorOwner);
      final engine = TutorEngine(c);
      Future<TutorReply> ask(
        TutorAction action,
        String subject, [
        String? id,
      ]) => engine.answer(
        subject: subject,
        lang: 'kk',
        action: action,
        contextId: id,
      );
      expect((await ask(TutorAction.weak, 'history')).contextId, 'h5:3–4:0');
      Future<void> select(String subject, String id, bool right) async {
        final reply = await ask(TutorAction.quiz, subject, id);
        final quiz = reply.quiz!;
        final turn = TutorTurn(
          thread: 'quiz',
          subject: subject,
          lang: 'kk',
          question: 'Мені тексер',
          action: TutorAction.quiz,
          reply: reply,
        );
        await history.add(c.tutorOwner, turn);
        final choice =
            (quiz.correctIndex + (right ? 0 : 1)) % quiz.options.length;
        await history.select(c.tutorOwner, turn, choice);
      }

      await select('history', 'h5:3–4:0', true);
      await select('math', 'math-1', false);
      expect((await ask(TutorAction.weak, 'math')).contextId, 'math-1');
      await select('math', 'math-1', true);
      expect((await ask(TutorAction.weak, 'math')).contextId, isNull);
      expect(c.mistakes, isEmpty);
      expect(c.history5Answers, isEmpty);
      expect(c.answeredToday, 0);
      final restored = fresh();
      await restored.load('guest');
      expect(restored.missed('guest', 'h5:3–4:0'), isFalse);
      expect(restored.missed('guest', 'math-1'), isFalse);
    },
  );
}
