import 'dart:convert';
import 'package:flutter/services.dart';
import 'models.dart';

class LessonRef {
  LessonRef(this.subject, this.lessonNumber, Map<String, dynamic> data)
    : inline = data['questions'],
      media = data["media"] ?? <String, dynamic>{},
      id = data['id'],
      title = LocalizedText.fromJson(data['title']),
      ids = List<String>.from(data['ids']);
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
  ContentBundle(this.subjects, this.sections);
  final List<SubjectMeta> subjects;
  final List<CourseSection> sections;
  late final lessons = sections.expand((s) => s.lessons).toList();
  late final byQuestion = {
    for (final l in lessons)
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

  List<String> mock(Set<String> seen, [Set<String>? selected]) => [
    for (final s in subjects)
      if (selected == null || selected.contains(s.id))
        ...sample(subjectIds(s.id), s.entPoints, seen),
  ];
}

class ContentRepository {
  static Future<ContentBundle> load() async {
    final data = jsonDecode(
      await rootBundle.loadString('assets/data/course/index.json'),
    );
    return parse(data);
  }

  static ContentBundle parse(Map<String, dynamic> data) {
    return ContentBundle(
      [for (final s in data['subjects']) SubjectMeta.fromJson(s)],
      [for (final section in data['sections']) CourseSection(section)],
    );
  }
}
