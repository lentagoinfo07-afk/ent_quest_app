import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;
import '../state/qadam_controller.dart';
import 'tutor_engine.dart';
import 'tutor_history.dart';
import 'tutor_models.dart';

class TutorUnavailable implements Exception {
  const TutorUnavailable([this.reason = 'unavailable']);
  final String reason;
}

class TutorService {
  TutorService(this.controller) : _engine = TutorEngine(controller);
  final QadamController controller;
  final TutorEngine _engine;

  Future<TutorTurn?> ask({
    required String owner,
    required String thread,
    required String subject,
    required String lang,
    required TutorAction action,
    required String question,
    String message = '',
    String? topic,
    String? contextId,
    String? picked,
    int variation = 0,
    QuizRound? round,
  }) async {
    bool allowed() =>
        !controller.mockExamActive && controller.tutorOwner == owner;
    if (!allowed() || !const {'history', 'math', 'reading'}.contains(subject)) {
      return null;
    }
    Future<Map<String, dynamic>?> request(Map<String, dynamic> data) async {
      try {
        final result = await controller.supabase.askBarys(data);
        if (!allowed()) return null;
        if (result != null) return result;
      } on FunctionException catch (e) {
        if (!allowed()) return null;
        final details = e.details;
        if (e.status == 429) {
          final reason = details is Map ? details['error'] : null;
          if (reason == 'daily_limit' || reason == 'minute_limit') {
            throw TutorUnavailable(reason as String);
          }
          throw const TutorUnavailable('quota');
        }
        if (e.status == 401) throw const TutorUnavailable('auth');
        throw const TutorUnavailable();
      } on Exception {
        if (!allowed()) return null;
      }
      throw const TutorUnavailable();
    }

    final general =
        message.trim().isNotEmpty &&
        message.length <= 1000 &&
        round == null &&
        picked == null &&
        action == TutorAction.explain;
    if (general) {
      final data = await request({
        'action': 'general',
        'lang': lang,
        'subject': subject,
        'message': message,
        if (topic != null && topic.trim().isNotEmpty && topic.length <= 250)
          'topic': topic,
      });
      if (!allowed()) return null;
      final text = data?['text'];
      if (text is String &&
          text.trim().isNotEmpty &&
          text.length <= 6000 &&
          (data?['general'] == true && data?['blocked'] == false ||
              data?['blocked'] == true)) {
        return TutorTurn(
          thread: thread,
          subject: subject,
          lang: lang,
          question: question,
          action: action,
          online: true,
          reply: TutorReply(
            text: text.trim(),
            contextId: contextId,
            topic: topic,
            blocked: data?['blocked'] == true,
          ),
        );
      }
      throw const TutorUnavailable();
    }
    action = TutorEngine.intentFor(action, message);
    var reply = await _engine.answer(
      subject: subject,
      lang: lang,
      action: action,
      message: message,
      contextId: round == null ? contextId : round.ids[round.index],
      picked: picked,
      variation: round == null ? variation : 0,
      round: round,
    );
    if (!allowed()) return null;
    var online = false;
    // Keep study actions grounded in the catalog.
    final id = reply.contextId;
    if (!reply.blocked &&
        reply.quiz == null &&
        id != null &&
        reply.source != null &&
        action != TutorAction.weak &&
        action != TutorAction.quiz) {
      final result = await request({
        'subject': subject,
        'lang': lang,
        'action': action.name,
        'message': message,
        'contextId': id,
        'picked': ?picked,
      });
      if (!allowed()) return null;
      if (result != null) {
        final text = result['text'];
        final source = result['source'];
        if (result['blocked'] == true) {
          reply = TutorReply(
            blocked: true,
            text: text is String && text.isNotEmpty && text.length < 550
                ? text
                : (lang == 'kk'
                      ? 'Көмек қазір қолжетімсіз.'
                      : 'Помощь сейчас недоступна.'),
          );
        } else if (result['blocked'] == false &&
            text is String &&
            text.trim().isNotEmpty &&
            text.length <= 6000 &&
            source is String &&
            source.isNotEmpty &&
            source.length <= 400 &&
            result['contextId'] == id) {
          reply = TutorReply(
            text: text,
            source: source,
            contextId: id,
            topic: reply.topic,
          );
          online = true;
        } else {
          throw const TutorUnavailable();
        }
      }
    }
    if (!allowed()) return null;
    return TutorTurn(
      thread: thread,
      subject: subject,
      lang: lang,
      question: question,
      action: action,
      reply: reply,
      online: online,
    );
  }
}
