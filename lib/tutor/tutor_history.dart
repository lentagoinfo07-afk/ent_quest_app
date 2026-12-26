import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/repository.dart';
import 'tutor_models.dart';

class TutorTurn {
  TutorTurn({
    required this.thread,
    required this.subject,
    required this.lang,
    required this.question,
    required this.reply,
    required this.action,
    this.selected,
    this.online = false,
  });

  final String thread, subject, lang, question;
  final TutorAction action;
  final TutorReply reply;
  final bool online;
  int? selected;

  Map<String, dynamic> toJson() => {
    'thread': thread,
    'subject': subject,
    'lang': lang,
    'question': question,
    'reply': reply.toJson(),
    'action': action.name,
    'selected': selected,
    'online': online,
  };

  factory TutorTurn.fromJson(Map<String, dynamic> json) => TutorTurn(
    thread: json['thread'],
    subject: json['subject'],
    lang: json['lang'],
    question: json['question'],
    reply: TutorReply.fromJson(json['reply']),
    action: TutorAction.values.byName(json['action']),
    selected: json['selected'],
    online: json['online'] == true,
  );
}

/// Device-local, separate from progress sync. The guest is a distinct profile.
class TutorHistory extends ChangeNotifier {
  static const limit = 80;
  String _key(String owner) => 'qadam.barys.v1.$owner';
  Iterable<String> _legacyKeys(String owner) =>
      ['kk', 'ru', 'en'].map((lang) => 'barys.v1.$owner.$lang');
  final _data = <String, List<TutorTurn>>{};
  final _missed = <String, Set<String>>{};
  final _pending = <String, Future<void>>{};
  bool _disposed = false;

  List<TutorTurn> turns(String owner) =>
      List.unmodifiable(_data[owner] ?? const []);
  bool loaded(String owner) => _data.containsKey(owner);
  bool missed(String owner, String id) => _missed[owner]?.contains(id) ?? false;

  // Tutor exercises stay separate from the course and its XP. The latest
  // attempt can correct a previous miss, even after the original chat expires.
  void _record(Set<String> missed, TutorTurn turn) {
    final id = turn.reply.contextId;
    final quiz = turn.reply.quiz;
    if (id == null || quiz == null || turn.selected == null) return;
    if (turn.selected == quiz.correctIndex) {
      missed.remove(id);
    } else {
      missed.add(id);
    }
  }

  Future<List<TutorTurn>> _legacy(
    SharedPreferences prefs,
    String owner,
    Set<String> missed,
  ) async {
    final result = <TutorTurn>[];
    ContentBundle? course;
    for (final key in _legacyKeys(owner)) {
      final misses = prefs.get('$key.missed');
      if (misses is List) {
        for (final id in misses.whereType<String>()) {
          missed.add(
            RegExp(r'^\d+(?:–\d+)?:\d+$').hasMatch(id) ? 'h5:$id' : id,
          );
        }
      }
      final raw = prefs.get(key);
      if (raw is! String) continue;
      final lang = key.endsWith('.kk') ? 'kk' : 'ru';
      final Object? entries;
      try {
        entries = jsonDecode(raw);
      } on FormatException {
        continue;
      }
      if (entries is! List) continue;
      course ??= await ContentRepository.load();
      for (final row in entries.whereType<Map>()) {
        final topic = row['topic'], question = row['q'], answer = row['a'];
        if (topic is! String || question is! String || answer is! String) {
          continue;
        }
        final paragraph = topic.startsWith('p:');
        final lesson = course.lessons.where((l) => l.id == topic).firstOrNull;
        if (!paragraph && lesson == null) continue;
        result.add(
          TutorTurn(
            thread: 'legacy:${key.split('.').last}:$topic',
            subject: lesson?.subject ?? 'history',
            lang: lang,
            question: question,
            action: TutorAction.explain,
            reply: TutorReply(
              text: answer,
              source: lesson?.title.of(lang) ?? '§ ${topic.substring(2)}',
              contextId: paragraph
                  ? 'h5:${topic.substring(2)}'
                  : lesson!.ids.firstOrNull,
            ),
          ),
        );
      }
    }
    return result;
  }

  Future<void> load(String owner) {
    if (loaded(owner)) return Future.value();
    return _pending.putIfAbsent(owner, () async {
      final prefs = await SharedPreferences.getInstance();
      final list = <TutorTurn>[];
      for (final line in prefs.getStringList(_key(owner)) ?? const <String>[]) {
        try {
          final turn = TutorTurn.fromJson(jsonDecode(line));
          if (const {'math', 'history', 'reading'}.contains(turn.subject)) {
            list.add(turn);
          }
        } on Object {
          // Skip one unreadable turn without dropping the remaining history.
          continue;
        }
      }
      // The presence of our own practice list marks a completed migration.
      // Keep the original keys until explicit deletion, even for corrupt rows.
      final saved = prefs.getStringList('${_key(owner)}.missed');
      final missed = saved?.toSet() ?? <String>{};
      if (saved == null) {
        final legacy = await _legacy(prefs, owner, missed);
        final migrating = legacy.isNotEmpty || missed.isNotEmpty;
        final existing = list.map((t) => t.thread).toSet();
        list.insertAll(0, legacy.where((t) => !existing.contains(t.thread)));
        for (final turn in list) {
          _record(missed, turn);
        }
        if (migrating) {
          if (list.length > limit) list.removeRange(0, list.length - limit);
          try {
            await _persist(prefs, owner, list, missed);
          } on Exception {
            // Keep the merged conversation usable and retry on the next save.
          }
        }
      }
      _missed[owner] = missed;
      _data[owner] = list;
      if (!_disposed) notifyListeners();
    });
  }

  Future<void> add(String owner, TutorTurn turn) async {
    await load(owner);
    final list = _data[owner]!..add(turn);
    if (list.length > limit) list.removeRange(0, list.length - limit);
    await _save(owner);
  }

  Future<void> select(String owner, TutorTurn turn, int index) async {
    if (_data[owner]?.contains(turn) != true ||
        turn.selected != null ||
        turn.reply.quiz == null ||
        index < 0 ||
        index >= turn.reply.quiz!.options.length) {
      return;
    }
    turn.selected = index;
    _record(_missed[owner]!, turn);
    await _save(owner);
  }

  Future<void> clear(String owner) async {
    await load(owner);
    _data[owner]!.clear();
    _missed[owner]!.clear();
    if (!_disposed) notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    for (final key in _legacyKeys(owner)) {
      await prefs.remove(key);
      await prefs.remove('$key.missed');
    }
    await prefs.remove(_key(owner));
    await prefs.remove('${_key(owner)}.missed');
  }

  Future<void> _save(String owner) async {
    if (!_disposed) notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs, owner, _data[owner]!, _missed[owner]!);
  }

  Future<void> _persist(
    SharedPreferences prefs,
    String owner,
    List<TutorTurn> list,
    Set<String> missed,
  ) async {
    final written = await prefs.setStringList(
      _key(owner),
      list.map((t) => jsonEncode(t.toJson())).toList(),
    );
    if (written) {
      await prefs.setStringList('${_key(owner)}.missed', missed.toList());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
