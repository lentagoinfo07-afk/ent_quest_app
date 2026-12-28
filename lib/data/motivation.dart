import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'publications.dart';

class Motivation {
  const Motivation(this.kk, this.ru, this.en);
  final String kk, ru, en;
  static const limit = 180;
  static const initial = Motivation(
    'Бүгін түсінбегеніңді сұраудан қорықпа. Әр сұрақ сені мақсатыңа жақындатады.',
    'Не бойся спрашивать о том, что пока непонятно. Каждый вопрос приближает тебя к цели.',
    'Ask about anything you don’t understand yet. Each question brings you closer to your goal.',
  );
  String text(String lang) => switch (lang) {
    'ru' => ru,
    'en' => en,
    _ => kk,
  };
  static String get _key => '${Publications.cache}.motivation';
  static Future<Motivation> read({bool cached = false}) async {
    if (Publications.local || cached) {
      final raw = await SharedPreferencesAsync().getString(_key);
      if (raw == null) return initial;
      final data = jsonDecode(raw);
      return Motivation(data['kk'], data['ru'], data['en']);
    }
    final data = await Publications.db
        .from('qadam_motivation')
        .select('kk,ru,en')
        .eq('id', 1)
        .single()
        .timeout(const Duration(seconds: 6));
    return Motivation(data['kk'], data['ru'], data['en']);
  }

  Map<String, String> get values => {
    'kk': kk.trim(),
    'ru': ru.trim(),
    'en': en.trim(),
  };
  Future<void> cache() =>
      SharedPreferencesAsync().setString(_key, jsonEncode(values));
  Future<void> publish() async {
    if (Publications.local) {
      if (!Publications.demo) throw StateError('Demo disabled');
      return cache();
    }
    await Publications.db
        .from('qadam_motivation')
        .update(values)
        .eq('id', 1)
        .select('id')
        .single()
        .timeout(const Duration(seconds: 10));
  }
}
