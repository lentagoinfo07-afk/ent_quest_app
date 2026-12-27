import '../state/qadam_controller.dart';
import 'tutor_engine.dart';
import 'tutor_history.dart';
import 'tutor_models.dart';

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
    // Never send chat history, learner scores or out-of-scope requests.
    final id = reply.contextId;
    final customMath = subject == 'math' && RegExp(r'\d').hasMatch(message);
    if (controller.supabase.tutorAvailable &&
        !customMath &&
        !reply.blocked &&
        reply.quiz == null &&
        id != null &&
        reply.source != null &&
        action != TutorAction.weak &&
        action != TutorAction.quiz &&
        variation == 0) {
      try {
        final result = await controller.supabase.askBarys({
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
          } else if (text is String &&
              text.isNotEmpty &&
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
          }
        }
      } on Exception {
        // Keep the verified local answer if the function is unavailable.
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
