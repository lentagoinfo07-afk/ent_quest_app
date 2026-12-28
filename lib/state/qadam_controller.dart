import '../data/publications.dart';
import '../data/motivation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../services/supabase_service.dart';
import '../tutor/tutor_history.dart';

class QadamController extends ChangeNotifier {
  QadamController({required this.supabase});

  late final _owner = supabase.currentUser?.id;
  late final _storageKey = _owner == null
      ? 'qadam_flutter_state_v1'
      : 'qadam_flutter_state_v1_$_owner';

  final SupabaseService supabase;

  ContentBundle? content;
  bool ready = false;
  bool onboardingDone = false;

  String lang = 'ru';
  ThemeMode themeMode = ThemeMode.light;
  bool soundEnabled = true;
  int dailyGoal = 5;
  int xp = 0;
  int hearts = 5;
  static const int maxHearts = 5;
  int answeredToday = 0;
  final dailyAnswers = <String, int>{};

  void _countAnswers(int count) {
    _markTodayActive();
    answeredToday += count;
    dailyAnswers[lastActiveDate!] = answeredToday;
  }

  String? examDate;
  String? restoredAt;
  void setExamDate(DateTime? value) {
    examDate = value?.toIso8601String().split('T').first;
    _persist();
    notifyListeners();
  }

  String? lastActiveDate;
  List<String> activeDates = [];
  Map<String, LessonRecord> completedLessons = {};
  List<String> mistakes = [];
  List<String> bookmarks = [];
  ExamResult? lastExamResult;

  String activeSubject = 'history';
  int tabIndex = 0; // 0: Path, 1: Test, 2: Barys, 3: Progress, 4: Profile
  bool _disposed = false;
  bool _mockExamActive = false;
  bool get mockExamActive => _mockExamActive;
  Future<void> _lockUpdates = Future.value();
  final tutorHistory = TutorHistory();
  String get tutorOwner => supabase.currentUser?.id ?? 'guest';

  void setMockExamActive(bool active) {
    if (_disposed || active == _mockExamActive) return;
    _mockExamActive = active;
    if (supabase.tutorAvailable) {
      final owner = tutorOwner;
      _lockUpdates = _lockUpdates
          .then((_) async {
            if (owner == tutorOwner) await supabase.syncMockLock(active);
          })
          .catchError((_) {
            // The local lock is effective even without a network connection.
          });
    }
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  Json historyMedia = {};
  String notice = '';
  Motivation motivation = Motivation.initial;
  bool _loadingMotivation = false;
  Future<void> refreshMotivation({bool initial = false}) async {
    if (_disposed ||
        _loadingMotivation ||
        (Publications.local && !Publications.demo)) {
      return;
    }
    _loadingMotivation = true;
    void show(Motivation value) {
      if (_disposed ||
          (motivation.kk == value.kk &&
              motivation.ru == value.ru &&
              motivation.en == value.en)) {
        return;
      }
      motivation = value;
      if (ready) notifyListeners();
    }

    try {
      if (initial && !Publications.local) {
        try {
          show(await Motivation.read(cached: true));
        } catch (_) {
          /* Ignore a stale cache. */
        }
      }
      final value = await Motivation.read();
      show(value);
      if (!Publications.local) await value.cache();
    } catch (_) {
      // Keep the previous message if the network is unavailable.
    } finally {
      _loadingMotivation = false;
    }
  }

  int catalogRevision = 0;
  String _snapshot = '{}';
  bool refreshing = false;
  Future<void> refreshCatalog({bool initial = false}) async {
    if (refreshing ||
        _disposed ||
        mockExamActive ||
        (!supabase.isSignedIn && !Publications.demo)) {
      return;
    }
    refreshing = true;
    try {
      Json data;
      try {
        data = await Publications.read();
      } catch (_) {
        if (!initial) return;
        data = await Publications.read(cached: true);
      }
      final hash = jsonEncode(data);
      if (hash == _snapshot) return;
      final next = await Publications.bundle(data);
      if (_disposed || mockExamActive) return;
      content = next;
      historyMedia = {
        for (final e in data.entries)
          if (e.key.startsWith('history-media-')) e.key: e.value,
      };
      notice = data['notice']?['text'] ?? '';
      _snapshot = hash;
      catalogRevision++;
      if (!initial) notifyListeners();
      if (!Publications.local) {
        await SharedPreferencesAsync().setString(Publications.cache, hash);
      }
    } catch (_) {
      /* Keep the last usable course offline. */
    } finally {
      refreshing = false;
    }
  }

  Future<void> init() async {
    unawaited(refreshMotivation(initial: true));
    final owner = _owner;
    content = await ContentRepository.load();
    if (_disposed || owner != supabase.currentUser?.id) return;
    await _loadLocal();
    if (supabase.isSignedIn ||
        const bool.fromEnvironment("QADAM_DEMO") &&
            const bool.fromEnvironment("dart.library.js_interop")) {
      await refreshCatalog(initial: true);
    }
    if (supabase.isConfigured) {
      if (supabase.isSignedIn) {
        await _syncFromCloud();
      }
    }
    if (_disposed) return;
    ready = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    tutorHistory.dispose();
    super.dispose();
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  int get streak {
    if (activeDates.isEmpty) return 0;
    final set = activeDates.toSet();
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);

    String fmt(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    if (!set.contains(fmt(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!set.contains(fmt(cursor))) return 0;
    }
    var count = 0;
    while (set.contains(fmt(cursor))) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// True when the user previously practiced before yesterday, but missed both yesterday and today.
  bool get missedDay {
    if (activeDates.isEmpty) return false;
    return streak == 0;
  }

  /// Progressive yurt milestones (0..4):
  /// 1: кереге (1 lesson), 2: уыки (2 lessons), 3: киіз (3 lessons), 4: шаңырақ (mock exam completed).
  int get unlockedYurtParts {
    var parts = completedLessons.length.clamp(0, 3);
    if (lastExamResult != null) parts = 4;
    return parts;
  }

  final selectedSections = <String, String>{};
  final history5Answers = <String, bool>{};

  final studiedHistory5 = <String>{};

  bool _markAnsweredTopic(String number, int total) {
    if (total <= 0 || studiedHistory5.contains(number)) return false;
    for (var i = 0; i < total; i++) {
      if (!history5Answers.containsKey('$number:$i')) return false;
    }
    return studiedHistory5.add(number);
  }

  void restoreHistory5Topics(Map<String, int> totals) {
    var changed = false;
    totals.forEach((number, total) {
      if (_markAnsweredTopic(number, total)) changed = true;
    });
    if (changed) {
      _persist();
      notifyListeners();
    }
  }

  void answerHistory5(String number, int index, int total, bool correct) {
    history5Answers['$number:$index'] = correct;
    _markAnsweredTopic(number, total);
    _countAnswers(1);
    _persist();
    notifyListeners();
  }

  final seen = <String>{};

  bool complete(CourseSection section) =>
      section.lessons.every((l) => completedLessons.containsKey(l.id));

  CourseSection get section {
    final list = content!.forSubject(activeSubject);
    return list.firstWhere(
      (s) => s.id == selectedSections[activeSubject],
      orElse: () =>
          list.firstWhere((s) => !complete(s), orElse: () => list.last),
    );
  }

  void selectSection(CourseSection next) {
    activeSubject = next.subject;
    selectedSections[activeSubject] = next.id;
    _persist();
    notifyListeners();
  }

  int points(SubjectMeta subject) {
    final records = content!.lessons
        .where((l) => l.subject == subject.id)
        .map((l) => completedLessons[l.id])
        .whereType<LessonRecord>();
    final total = records.fold<int>(0, (sum, r) => sum + r.total);
    final correct = records.fold<int>(0, (sum, r) => sum + r.bestCorrect);
    return total == 0 ? 0 : (correct * subject.entPoints / total).round();
  }

  int get estimatedBlockScore =>
      content?.subjects.fold<int>(0, (sum, s) => sum + points(s)) ?? 0;
  int completedLessonsForSubject(String id) => content!.lessons
      .where((l) => l.subject == id && completedLessons.containsKey(l.id))
      .length;

  void _hapticClick() {
    if (soundEnabled) {
      HapticFeedback.selectionClick();
      SystemSound.play(SystemSoundType.click);
    }
  }

  void setTab(int index) {
    _hapticClick();
    if (index == 0) unawaited(refreshMotivation());
    tabIndex = index;
    notifyListeners();
  }

  void setSubject(String subjectId) {
    if (activeSubject == subjectId) return;
    _hapticClick();
    activeSubject = subjectId;
    _persist();
    notifyListeners();
  }

  void setLanguage(String nextLang) {
    _hapticClick();
    lang = nextLang;
    _persist();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _hapticClick();
    themeMode = mode;
    _persist();
    notifyListeners();
  }

  void toggleSound() {
    soundEnabled = !soundEnabled;
    if (soundEnabled) HapticFeedback.selectionClick();
    _persist();
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    _hapticClick();
    dailyGoal = goal;
    _persist();
    notifyListeners();
  }

  void completeOnboarding() {
    _hapticClick();
    onboardingDone = true;
    _persist();
    notifyListeners();
  }

  void _markTodayActive() {
    final iso = _todayIso();
    if (lastActiveDate != iso) {
      answeredToday = 0;
      lastActiveDate = iso;
    }
    if (!activeDates.contains(iso)) {
      activeDates.add(iso);
    }
  }

  void recordAnswer({required String questionId, required bool isCorrect}) {
    _countAnswers(1);
    seen.add(questionId);
    if (isCorrect) {
      xp += 10;
      mistakes.remove(questionId);
    } else {
      hearts = (hearts - 1).clamp(0, maxHearts);
      if (!mistakes.contains(questionId)) {
        mistakes.add(questionId);
      }
    }
    _persist();
    notifyListeners();
  }

  void finishLesson({
    required String lessonId,
    required int correctCount,
    required int totalQuestions,
  }) {
    final previous = section;
    final wasComplete = complete(previous);
    final prev = completedLessons[lessonId];
    final bonus = correctCount == totalQuestions ? 15 : 5;
    xp += bonus;
    completedLessons[lessonId] = LessonRecord(
      bestCorrect: prev != null && prev.bestCorrect > correctCount
          ? prev.bestCorrect
          : correctCount,
      total: totalQuestions,
      lastCorrect: correctCount,
    );
    if (!wasComplete && complete(previous)) {
      final list = content!.forSubject(activeSubject);
      final index = list.indexOf(previous);
      if (index + 1 < list.length) {
        selectedSections[activeSubject] = list[index + 1].id;
      }
    }
    _markTodayActive();
    _persist();
    notifyListeners();
  }

  void finishExam(
    ExamResult result, {
    required Iterable<String> answered,
    required bool mock,
  }) {
    if (mock) lastExamResult = result;
    seen.addAll(answered);
    _countAnswers(answered.length);
    mistakes.removeWhere(
      (id) => answered.contains(id) && !result.wrongIds.contains(id),
    );
    xp += (mock && answered.isNotEmpty ? 25 : 0) + (result.totalCorrect * 2);
    for (final qid in result.wrongIds) {
      if (!mistakes.contains(qid)) mistakes.add(qid);
    }
    _persist();
    notifyListeners();
  }

  void toggleBookmark(String questionId) {
    _hapticClick();
    if (bookmarks.contains(questionId)) {
      bookmarks.remove(questionId);
    } else {
      bookmarks.add(questionId);
    }
    _persist();
    notifyListeners();
  }

  void clearMistake(String questionId) {
    _hapticClick();
    mistakes.remove(questionId);
    _persist();
    notifyListeners();
  }

  void restoreHearts() {
    _hapticClick();
    if (hearts < maxHearts) restoredAt = DateTime.now().toIso8601String();
    hearts = maxHearts;
    _persist();
    notifyListeners();
  }

  Future<void> resetAllProgress({String? historyOwner}) async {
    await tutorHistory.clear(historyOwner ?? tutorOwner);
    onboardingDone = true;
    xp = 0;
    hearts = maxHearts;
    answeredToday = 0;
    lastActiveDate = null;
    activeDates = [];
    dailyAnswers.clear();
    restoredAt = null;
    examDate = null;
    completedLessons = {};
    selectedSections.clear();
    seen.clear();
    studiedHistory5.clear();
    history5Answers.clear();
    activeSubject = "history";
    mistakes = [];
    bookmarks = [];
    lastExamResult = null;
    await _persist();
    notifyListeners();
  }

  Map<String, dynamic> _learningState() => {
    'onboardingDone': onboardingDone,
    'activeSubject': activeSubject,
    'sections': selectedSections,
    'history5Answers': history5Answers,
    'history5': studiedHistory5.toList(),
    'seen': seen.toList(),
    'dailyAnswers': dailyAnswers,
    'examDate': examDate,
    'restoredAt': restoredAt,
  };

  Map<String, dynamic> _toLocalMap() => {
    ..._learningState(),
    'lang': lang,
    'theme': themeMode == ThemeMode.dark ? 'dark' : 'light',
    'sound': soundEnabled,
    'dailyGoal': dailyGoal,
    'xp': xp,
    'hearts': hearts,
    'answeredToday': answeredToday,
    'lastActiveDate': lastActiveDate,
    'activeDates': activeDates,
    'completedLessons': completedLessons.map((k, v) => MapEntry(k, v.toJson())),
    'mistakes': mistakes,
    'bookmarks': bookmarks,
    'lastExamResult': lastExamResult?.toJson(),
  };

  void _restoreLearningState(Map<String, dynamic> data) {
    examDate = data['examDate'] as String?;
    restoredAt = data['restoredAt'] as String?;
    onboardingDone = data['onboardingDone'] as bool? ?? false;
    if (content!.subjects.any((s) => s.id == data['activeSubject'])) {
      activeSubject = data['activeSubject'];
    }
    selectedSections
      ..clear()
      ..addAll(Map<String, String>.from(data['sections'] ?? {}));
    history5Answers
      ..clear()
      ..addAll(Map<String, bool>.from(data['history5Answers'] ?? {}));
    studiedHistory5
      ..clear()
      ..addAll(List<String>.from(data['history5'] ?? []));
    seen
      ..clear()
      ..addAll(List<String>.from(data['seen'] ?? []));
    dailyAnswers
      ..clear()
      ..addAll(Map<String, int>.from(data['dailyAnswers'] ?? {}));
  }

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _restoreLearningState(data);
      lang = data['lang'] as String? ?? 'ru';
      themeMode = data['theme'] == 'dark' ? ThemeMode.dark : ThemeMode.light;
      soundEnabled = data['sound'] as bool? ?? true;
      dailyGoal = (data['dailyGoal'] as num?)?.toInt() ?? 5;
      xp = (data['xp'] as num?)?.toInt() ?? 0;
      hearts = (data['hearts'] as num?)?.toInt() ?? maxHearts;
      answeredToday = (data['answeredToday'] as num?)?.toInt() ?? 0;
      lastActiveDate = data['lastActiveDate'] as String?;

      if (lastActiveDate != null) dailyAnswers[lastActiveDate!] = answeredToday;
      if (lastActiveDate != null && lastActiveDate != _todayIso()) {
        answeredToday = 0;
      }
      activeDates = (data['activeDates'] as List<dynamic>? ?? [])
          .cast<String>();
      final comp = data['completedLessons'] as Map<String, dynamic>? ?? {};
      completedLessons = comp.map(
        (k, v) => MapEntry(k, LessonRecord.fromJson(v as Map<String, dynamic>)),
      );
      mistakes = (data['mistakes'] as List<dynamic>? ?? []).cast<String>();
      bookmarks = (data['bookmarks'] as List<dynamic>? ?? []).cast<String>();
      if (data['lastExamResult'] is Map<String, dynamic>) {
        lastExamResult = ExamResult.fromJson(
          data['lastExamResult'] as Map<String, dynamic>,
        );
      }
    } catch (_) {
      // Fall back to fresh guest state if local storage is malformed.
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_toLocalMap()));
    if (supabase.isSignedIn &&
        supabase.currentUser?.id == _owner &&
        !_disposed) {
      unawaited(
        supabase
            .pushProgress({
              'learning_state': _learningState(),
              'display_name': supabase.userDisplayName,
              'lang': lang,
              'theme': themeMode == ThemeMode.dark ? 'dark' : 'light',
              'sound': soundEnabled,
              'daily_goal': dailyGoal,
              'xp': xp,
              'hearts': hearts,
              'answered_today': answeredToday,
              'last_active_date': lastActiveDate,
              'active_dates': activeDates,
              'completed_lessons': completedLessons.map(
                (k, v) => MapEntry(k, v.toJson()),
              ),
              'mistakes': mistakes,
              'bookmarks': bookmarks,
              'last_exam_result': lastExamResult?.toJson(),
            })
            .catchError((_) {}),
      );
    }
  }

  Future<void> _syncFromCloud() async {
    try {
      final remote = await supabase.pullProgress();
      if (_disposed || _owner != supabase.currentUser?.id) return;
      if (remote == null) {
        // Seed cloud from guest progress on first sign-in!
        await _persist();
        return;
      }
      final remoteXp = (remote['xp'] as num?)?.toInt() ?? 0;
      if (remoteXp >= xp) {
        final state = remote['learning_state'];
        if (state is Map<String, dynamic> && state.isNotEmpty) {
          _restoreLearningState(state);
        }
        xp = remoteXp;
        lang = remote['lang'] as String? ?? lang;
        themeMode = remote['theme'] == 'dark'
            ? ThemeMode.dark
            : ThemeMode.light;
        soundEnabled = remote['sound'] as bool? ?? soundEnabled;
        dailyGoal = (remote['daily_goal'] as num?)?.toInt() ?? dailyGoal;
        hearts = (remote['hearts'] as num?)?.toInt() ?? hearts;
        answeredToday =
            (remote['answered_today'] as num?)?.toInt() ?? answeredToday;
        lastActiveDate =
            remote['last_active_date'] as String? ?? lastActiveDate;
        if (lastActiveDate != _todayIso()) answeredToday = 0;
        activeDates = (remote['active_dates'] as List<dynamic>? ?? [])
            .cast<String>();
        final comp = remote['completed_lessons'] as Map<String, dynamic>? ?? {};
        completedLessons = comp.map(
          (k, v) =>
              MapEntry(k, LessonRecord.fromJson(v as Map<String, dynamic>)),
        );
        mistakes = (remote['mistakes'] as List<dynamic>? ?? []).cast<String>();
        bookmarks = (remote['bookmarks'] as List<dynamic>? ?? [])
            .cast<String>();
        if (remote['last_exam_result'] is Map<String, dynamic>) {
          lastExamResult = ExamResult.fromJson(
            remote['last_exam_result'] as Map<String, dynamic>,
          );
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_storageKey, jsonEncode(_toLocalMap()));
      } else {
        await _persist();
      }
    } catch (_) {
      // Offline / transient network error: keep local progress intact.
    }
  }
}
