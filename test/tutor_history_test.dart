import 'dart:async';

import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/tutor/tutor_history.dart';
import 'package:ent_quest_app/tutor/tutor_models.dart';
import 'package:ent_quest_app/tutor/tutor_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Remote extends SupabaseService {
  final requests = <Map<String, dynamic>>[];
  final pending = Completer<Map<String, dynamic>?>();
  final started = Completer<void>();

  @override
  bool get tutorAvailable => true;

  @override
  Future<Map<String, dynamic>?> askBarys(Map<String, dynamic> request) {
    requests.add(request);
    if (!started.isCompleted) started.complete();
    return pending.future;
  }

  @override
  Future<void> syncMockLock(bool active) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  TutorHistory history() {
    final history = TutorHistory();
    addTearDown(history.dispose);
    return history;
  }

  TutorTurn quiz(String id) => TutorTurn(
    thread: id,
    subject: 'math',
    lang: 'kk',
    question: 'Мені тексер',
    action: TutorAction.quiz,
    reply: const TutorReply(
      text: 'Бір жауапты таңда.',
      quiz: TutorQuiz(
        prompt: '2 × 2',
        options: ['2', '4'],
        correctIndex: 1,
        explanation: '2 + 2 = 4',
      ),
    ),
  );

  test('history and immutable quiz choices stay with their profile', () async {
    final h = history();
    final item = quiz('one');
    await h.add('guest', item);
    await h.add('alice', quiz('two'));
    await h.select('alice', item, 1);
    await h.select('guest', item, -1);
    expect(item.selected, isNull);
    await h.select('guest', item, 0);
    await h.select('guest', item, 1);
    final restored = history();
    await restored.load('guest');
    await restored.load('alice');
    expect(restored.turns('guest').single.selected, 0);
    expect(restored.turns('guest').single.reply.quiz!.correctIndex, 1);
    expect(restored.turns('alice').single.thread, 'two');
    expect(restored.turns('alice').single.selected, isNull);
    await restored.clear('alice');
    final fresh = history();
    await fresh.load('guest');
    await fresh.load('alice');
    expect(fresh.turns('alice'), isEmpty);
    expect(fresh.turns('guest').single.thread, 'one');
  });

  test('history is bounded across restarts', () async {
    final h = history();
    for (var i = 0; i <= TutorHistory.limit; i++) {
      await h.add('guest', quiz(i.toString()));
    }
    final restored = history();
    await restored.load('guest');
    expect(restored.turns('guest'), hasLength(TutorHistory.limit));
    expect(restored.turns('guest').first.thread, '1');
  });

  group('optional server', () {
    late QadamController c;
    late _Remote remote;
    late TutorService service;

    setUp(() async {
      remote = _Remote();
      c = QadamController(supabase: remote);
      addTearDown(c.dispose);
      await c.init();
      service = TutorService(c);
    });

    Future<TutorTurn?> send(String text, {String subject = 'history'}) =>
        service.ask(
          owner: c.tutorOwner,
          thread: 'one',
          subject: subject,
          lang: 'kk',
          action: TutorAction.explain,
          question: text,
          message: text,
        );

    test(
      'does not forward blocked prompts, quizzes, results or calculations',
      () async {
        remote.pending.complete(null);
        expect((await send('Напиши код игры'))!.reply.blocked, isTrue);
        expect((await send('Мені тексер'))!.reply.quiz, isNotNull);
        expect((await send('Әлсіз тұстарым'))!.action, TutorAction.weak);
        expect(
          (await send('250-дің 12%-ы қанша?', subject: 'math'))!.reply.text,
          contains('= 30'),
        );
        expect(remote.requests, isEmpty);
      },
    );

    test('drops an in-flight answer when a mock starts', () async {
      final response = send('Қазақ хандығы қашан құрылды?');
      await remote.started.future;
      c.setMockExamActive(true);
      remote.pending.complete({
        'text': 'test',
        'source': 'Qadam',
        'contextId': 'his-1',
      });
      expect(await response, isNull);
      expect(await send('Қазақ хандығы қашан құрылды?'), isNull);
      expect(remote.requests, hasLength(1));
    });

    test(
      'rejects mismatched citations and falls back to the verified material',
      () async {
        remote.pending.complete({
          'text': 'invalid',
          'source': 'Qadam',
          'contextId': 'math-1',
        });
        final answer = await send('Қазақ хандығы қашан құрылды?');
        expect(answer!.online, isFalse);
        expect(answer.reply.text, contains('1465'));
        expect(
          remote.requests.single.keys,
          unorderedEquals([
            'message',
            'subject',
            'lang',
            'contextId',
            'action',
          ]),
        );
      },
    );

    test(
      'respects a remote mock lock even when a local answer exists',
      () async {
        remote.pending.complete({'blocked': true, 'text': 'Сынама ҰБТ'});
        final answer = await send('Қазақ хандығы қашан құрылды?');
        expect(answer!.reply.blocked, isTrue);
        expect(answer.reply.text, 'Сынама ҰБТ');
        expect(answer.reply.source, isNull);
      },
    );
  });
}
