import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  final _data = <String, List<TutorTurn>>{};
  final _pending = <String, Future<void>>{};
  bool _disposed = false;

  List<TutorTurn> turns(String owner) =>
      List.unmodifiable(_data[owner] ?? const []);
  bool loaded(String owner) => _data.containsKey(owner);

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
    await _save(owner);
  }

  Future<void> clear(String owner) async {
    await load(owner);
    _data[owner]!.clear();
    await _save(owner);
  }

  Future<void> _save(String owner) async {
    if (!_disposed) notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final list = _data[owner]!;
    if (list.isEmpty) {
      await prefs.remove(_key(owner));
    } else {
      await prefs.setStringList(
        _key(owner),
        list.map((t) => jsonEncode(t.toJson())).toList(),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
