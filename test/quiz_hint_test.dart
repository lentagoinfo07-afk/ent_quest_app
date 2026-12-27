import 'package:ent_quest_app/data/models.dart';
import 'package:ent_quest_app/services/supabase_service.dart';
import 'package:ent_quest_app/state/qadam_controller.dart';
import 'package:ent_quest_app/tutor/quiz_hint.dart';
import 'package:flutter_test/flutter_test.dart';

class _Service extends SupabaseService {
  @override
  bool get tutorAvailable => true;
  @override
  Future<void> syncMockLock(bool active) async {}
  Map<String, dynamic>? sent;
  String hint = 'Бұл деректі қолмен ұстап көруге бола ма?';
  @override
  Future<Map<String, dynamic>?> askBarys(Map<String, dynamic> request) async {
    sent = request;
    return {'blocked': false, 'hint': hint, 'contextId': 'h5:1:0'};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Only question identity is sent, leaked options and mock hints are suppressed',
    () async {
      final api = _Service();
      final c = QadamController(supabase: api);
      addTearDown(c.dispose);
      const option = LocalizedText(
        kk: 'Тас қырғыш',
        ru: 'Скребок',
        en: 'Scraper',
      );
      const q = QuestionItem(
        id: 'h5:1:0',
        subject: 'history',
        prompt: option,
        options: [option],
        correctIndex: 0,
        explanation: option,
      );
      expect(await requestQuizHint(c, q, true), api.hint);
      expect(api.sent, {
        'action': 'hint',
        'subject': 'history',
        'lang': 'kk',
        'contextId': q.id,
        'message': '',
      });
      for (final bad in [
        'Тас қырғышты таңдайсың ба?',
        'Бұл сан 600 болуы мүмкін бе?',
      ]) {
        api.hint = bad;
        expect(await requestQuizHint(c, q, true), isNull);
      }
      api.sent = null;
      c.setMockExamActive(true);
      expect(await requestQuizHint(c, q, true), isNull);
      expect(api.sent, isNull);
    },
  );
}
