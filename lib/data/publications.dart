import 'dart:convert';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import 'repository.dart';

typedef Json = Map<String, dynamic>;

class Publications {
  static const demo = bool.fromEnvironment('QADAM_DEMO');
  static bool get local => !AppConfig.isSupabaseConfigured;
  static SupabaseClient get db => Supabase.instance.client;
  static String get cache =>
      local ? 'qadam.demo.v2' : 'qadam.published.${AppConfig.supabaseUrl}';
  static Future<bool> authorized() async =>
      local ? demo : await db.rpc('qadam_is_editor') == true;

  static Future<Json> read({bool cached = false}) async {
    final prefs = SharedPreferencesAsync();
    if (local || cached) {
      if (local && !demo) return {};
      return jsonDecode(await prefs.getString(cache) ?? '{}');
    }
    final rows = await db
        .from('qadam_publications')
        .select('id,body')
        .timeout(const Duration(seconds: 6));
    return {for (final r in rows) r['id']: r['body']};
  }

  static Future<void> write(String id, Json body) async {
    if (local) {
      if (!demo) throw StateError('Demo disabled');
      final data = await read();
      data[id] = body;
      await SharedPreferencesAsync().setString(cache, jsonEncode(data));
    } else {
      await db.from('qadam_publications').upsert({'id': id, 'body': body});
    }
  }

  static Future<Json> index(Json entries) async {
    final Json data = jsonDecode(
      await rootBundle.loadString('assets/data/course/index.json'),
    );
    final sections = data['sections'] as List;
    for (final s in sections) {
      final list = s['lessons'] as List;
      final order = [
        for (final l in list) l['id'] as String,
        ...(entries.keys.toList()..sort()),
      ];
      for (final e in entries.entries) {
        final patch = e.value;
        if (e.key == 'notice' || patch['section'] != s['id']) continue;
        final original = list.where((l) => l['id'] == e.key).firstOrNull;
        list.removeWhere((l) => l['id'] == e.key);
        if (patch['hidden'] == true) continue;
        final questions = patch['questions'] as List;
        if (questions.isEmpty ||
            questions.any(
              (q) =>
                  q['subject'] != s['subject'] ||
                  q['correctIndex'] < 0 ||
                  q['correctIndex'] >= q['options'].length,
            )) {
          throw const FormatException('Invalid quiz');
        }
        // A title, translation or video edit must not change exam selection.
        // Positional metadata is only valid for the same question sequence.
        final ids = [for (final q in questions) q['id']];
        final unchanged =
            original != null && listEquals(original['ids'] as List, ids);
        list.add(<String, dynamic>{
          ...patch,
          if (original?['historyTopic'] != null)
            'historyTopic': original['historyTopic'],
          for (final key in ['levels', 'domains', 'passages', 'skills'])
            if (unchanged && !patch.containsKey(key) && original[key] != null)
              key: original[key],
          'id': e.key,
          'ids': ids,
        });
      }
      list.sort(
        (a, b) => order.indexOf(a['id']).compareTo(order.indexOf(b['id'])),
      );
    }
    sections.removeWhere((s) => s['lessons'].isEmpty);
    for (final sub in data['subjects']) {
      if (!sections.any((s) => s['subject'] == sub['id'])) {
        throw const FormatException('Missing subject');
      }
    }
    data['historyEdits'] = <String, dynamic>{
      for (final e in entries.entries)
        if (e.key.startsWith('history-media-') ||
            e.key.startsWith('history-case-'))
          e.key: e.value,
    };
    return data;
  }

  static Future<ContentBundle> bundle(Json entries) async {
    final data = await index(entries);
    return ContentRepository.parse(data);
  }

  static Future<List<Json>> students() async {
    if (local) return [];
    return List<Json>.from(await db.rpc('qadam_student_grades'));
  }
}
