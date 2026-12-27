import 'dart:convert';
import 'package:flutter/services.dart';
import 'models.dart';

class LessonRef {
  LessonRef(this.subject, this.lessonNumber, Map<String, dynamic> data)
    : historyTopic = data['historyTopic'],
      skills = List<String>.from(data['skills'] ?? const []),
      levels = data['levels'] ?? '',
      domains = data['domains'] ?? '',
      passages = List<int>.from(data['passages'] ?? const []),
      contextIds = data['questions'] == null
          ? Set<String>.from(data['contextIds'] ?? const [])
          : {
              for (final q in data['questions'])
                if (q['context'] != null) q['id'] as String,
            },
      inline = data['questions'],
      media = data["media"] ?? <String, dynamic>{},
      id = data['id'],
      title = LocalizedText.fromJson(data['title']),
      ids = List<String>.from(data['ids']);
  final String? historyTopic;
  final List<String> skills;
  final String levels, domains;
  final List<int> passages;
  final Set<String> contextIds;
  final List? inline;
  final Map<String, dynamic> media;
  final String subject, id;
  final int lessonNumber;
  final LocalizedText title;
  final List<String> ids;

  Future<List> rawQuestions() async {
    if (inline != null) return inline!;
    final raw = await rootBundle.loadString(
      'assets/data/course/$id.json',
      cache: false,
    );
    return jsonDecode(raw) as List;
  }

  Future<LessonItem> load() async {
    final questions = (await rawQuestions())
        .map((q) => QuestionItem.fromJson(q))
        .toList();
    return LessonItem(
      id: id,
      subject: subject,
      lessonNumber: lessonNumber,
      title: title,
      questions: questions,
    );
  }
}

class CourseSection {
  CourseSection(Map<String, dynamic> data)
    : id = data['id'],
      subject = data['subject'],
      title = LocalizedText.fromJson(data['title']),
      lessons = [
        for (final entry in (data['lessons'] as List).indexed)
          LessonRef(data['subject'], entry.$1 + 1, entry.$2),
      ];
  final String id, subject;
  final LocalizedText title;
  final List<LessonRef> lessons;
  List<String> get ids => lessons.expand((l) => l.ids).toList();
}

class ContentBundle {
  ContentBundle(
    this.subjects,
    this.sections,
    this.historyCases, [
    this.historyEdits = const {},
  ]);
  final Map<String, dynamic> historyEdits;
  final List<LessonRef> historyCases;
  late final questionSources = [...lessons, ...historyCases];
  final List<SubjectMeta> subjects;
  final List<CourseSection> sections;
  late final lessons = sections.expand((s) => s.lessons).toList();
  late final byQuestion = {
    for (final l in questionSources)
      for (final id in l.ids) id: l,
  };
  List<CourseSection> forSubject(String subject) =>
      sections.where((s) => s.subject == subject).toList();
  List<String> subjectIds(String subject) =>
      forSubject(subject).expand((s) => s.ids).toList();

  Future<List<QuestionItem>> questions(Iterable<String> ids) async {
    final keys = ids.where(byQuestion.containsKey).toSet();
    final requiredLessons = keys.map((id) => byQuestion[id]!).toSet();
    final loaded = await Future.wait(requiredLessons.map((l) => l.load()));
    final lookup = {
      for (final lesson in loaded)
        for (final q in lesson.questions) q.id: q,
    };
    return [for (final key in keys) lookup[key]!];
  }

  List<String> sample(Iterable<String> pool, int count, Set<String> seen) {
    final keys = pool.toSet().toList()..shuffle();
    return [
      ...keys.where((id) => !seen.contains(id)),
      ...keys.where(seen.contains),
    ].take(count).toList();
  }

  // Keep each five-question passage intact, preferring unattempted sets.
  List<String> _historyMock(Set<String> seen) {
    final standalone = [
      for (final l in lessons.where((l) => l.subject == 'history'))
        for (final id in l.ids)
          if (!l.contextIds.contains(id)) id,
    ];
    final groups = [...historyCases]..shuffle();
    int used(LessonRef group) => group.ids.where(seen.contains).length;
    groups.sort((a, b) => used(a).compareTo(used(b)));
    // Spread matching exercises across themes before reusing a theme.
    final themes = <String>{};
    final direct = <String>[];
    final ordered = sample(standalone, standalone.length, seen);
    for (final used in [false, true]) {
      final deferred = <String>[];
      for (final id in ordered) {
        if (seen.contains(id) != used) continue;
        final theme = byQuestion[id]!.title.ru;
        if (themes.add(theme)) {
          direct.add(id);
        } else {
          deferred.add(id);
        }
        if (direct.length == 10) break;
      }
      direct.addAll(deferred.take(10 - direct.length));
      if (direct.length == 10) break;
    }
    // A published course can hide the original lessons.
    if (direct.length < 10) {
      direct.addAll(
        sample(
          subjectIds('history').where((id) => !direct.contains(id)),
          10 - direct.length,
          seen,
        ),
      );
    }
    return [...direct, for (final group in groups.take(2)) ...group.ids];
  }

  // Select from the entire subject so a mock is not tied to the active lesson.
  // Prefer new items, then missing domains and skills from different lessons.
  List<String> _mathMock(Set<String> seen) {
    final pool = <({String id, String level, String domain, String lesson})>[
      for (final l in lessons.where((l) => l.subject == 'math'))
        if (l.ids.length == l.levels.length && l.ids.length == l.domains.length)
          for (final (i, id) in l.ids.indexed)
            (
              id: id,
              level: l.levels[i],
              domain: l.domains[i],
              lesson: l.skills.length == l.ids.length ? l.skills[i] : l.id,
            ),
    ]..shuffle();
    final chosen = <String>{}, domains = <String>{}, skills = <String>{};
    for (final level in 'AAAAABBBCC'.split('')) {
      final options = pool.where(
        (q) => q.level == level && !chosen.contains(q.id),
      );
      if (options.isEmpty) continue;
      // Save scarce basic items for future variants when choosing the
      // fifth basic task after each of the four domains has appeared.
      final remaining = <String, int>{};
      if (level == 'A' && domains.length == 4) {
        for (final q in options.where((q) => !seen.contains(q.id))) {
          remaining.update(q.domain, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      final next = options.reduce((a, b) {
        if (seen.contains(a.id) != seen.contains(b.id)) {
          return seen.contains(a.id) ? b : a;
        }
        if (domains.contains(a.domain) != domains.contains(b.domain)) {
          return domains.contains(a.domain) ? b : a;
        }
        final left = remaining[a.domain] ?? 0, right = remaining[b.domain] ?? 0;
        if (left != right) return left > right ? a : b;
        return skills.contains(a.lesson) && !skills.contains(b.lesson) ? b : a;
      });
      chosen.add(next.id);
      domains.add(next.domain);
      skills.add(next.lesson);
    }
    if (chosen.length < 10) {
      chosen.addAll(
        sample(
          subjectIds('math').where((id) => !chosen.contains(id)),
          10 - chosen.length,
          seen,
        ),
      );
    }
    return chosen.toList()..shuffle();
  }

  List<String> _readingMock(Set<String> seen) {
    final blocks = <int, List<List<String>>>{2: [], 3: [], 5: []};
    for (final l in lessons.where((l) => l.subject == 'reading')) {
      var start = 0;
      for (final count in l.passages) {
        final end = start + count;
        blocks[count]!.add(l.ids.sublist(start, end));
        start = end;
      }
    }
    final result = <String>[];
    for (final choices in blocks.values) {
      if (choices.isEmpty) return sample(subjectIds('reading'), 10, seen);
      choices.shuffle();
      int attempted(List<String> ids) => ids.where(seen.contains).length;
      final themes = {for (final id in result) ...byQuestion[id]!.skills};
      bool related(List<String> group) =>
          byQuestion[group.first]!.skills.any(themes.contains);
      choices.sort((a, b) {
        final diff = attempted(a).compareTo(attempted(b));
        if (diff != 0 || related(a) == related(b)) return diff;
        return related(a) ? 1 : -1;
      });
      result.addAll(choices.first);
    }
    return result;
  }

  List<String> mock(Set<String> seen, [Set<String>? selected]) => [
    for (final s in subjects)
      if (selected == null || selected.contains(s.id))
        ...switch (s.id) {
          'history' => _historyMock(seen),
          'math' => _mathMock(seen),
          'reading' => _readingMock(seen),
          _ => sample(subjectIds(s.id), s.entPoints, seen),
        },
  ];
}

class ContentRepository {
  static Future<ContentBundle> load() async {
    final data = jsonDecode(
      await rootBundle.loadString('assets/data/course/index.json'),
    );
    return parse(data);
  }

  static Future<ContentBundle> parse(Map<String, dynamic> data) async {
    final cases =
        jsonDecode(
              await rootBundle.loadString('assets/data/history_cases.json'),
            )
            as List;
    final Map<String, dynamic> edits = data['historyEdits'] ?? {};
    for (final row in cases) {
      final patch = edits[row['id']];
      if (patch == null) continue;
      final List qs = patch['questions'];
      final List old = row['questions'];
      if (qs.length != old.length ||
          qs.asMap().entries.any(
            (e) =>
                e.value['id'] != old[e.key]['id'] ||
                e.value['subject'] != 'history',
          )) {
        throw const FormatException('Invalid history passage');
      }
      row['title'] = patch['title'];
      row['passage'] = patch['passage'];
      row['questions'] = qs;
    }
    return ContentBundle(
      [for (final s in data['subjects']) SubjectMeta.fromJson(s)],
      [for (final section in data['sections']) CourseSection(section)],
      [
        for (final row in cases)
          LessonRef('history', 0, {
            'id': row['id'],
            'title': row['title'],
            'ids': [for (final q in row['questions']) q['id']],
            'questions': [
              for (final q in row['questions'])
                <String, dynamic>{
                  ...q as Map<String, dynamic>,
                  'context': {'title': row['title'], 'body': row['passage']},
                },
            ],
          }),
      ],
      edits,
    );
  }
}
