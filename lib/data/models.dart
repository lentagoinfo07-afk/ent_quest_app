class LocalizedText {
  const LocalizedText({required this.kk, required this.ru, required this.en});

  final String kk;
  final String ru;
  final String en;

  String of(String lang) => switch (lang) {
    'kk' => kk,
    'en' => en,
    _ => ru,
  };

  factory LocalizedText.fromJson(Map<String, dynamic> json) => LocalizedText(
    kk: json['kk'] as String? ?? '',
    ru: json['ru'] as String? ?? '',
    en: json['en'] as String? ?? '',
  );
}

class SubjectMeta {
  const SubjectMeta({
    required this.id,
    required this.entPoints,
    required this.title,
    required this.shortTitle,
  });

  final String id;
  final int entPoints;
  final LocalizedText title;
  final LocalizedText shortTitle;

  factory SubjectMeta.fromJson(Map<String, dynamic> json) => SubjectMeta(
    id: json['id'] as String,
    entPoints: json['entPoints'] as int,
    title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
    shortTitle: LocalizedText.fromJson(
      json['shortTitle'] as Map<String, dynamic>,
    ),
  );
}

class ContextExcerpt {
  const ContextExcerpt({required this.title, required this.body});
  final LocalizedText title;
  final LocalizedText body;

  factory ContextExcerpt.fromJson(Map<String, dynamic> json) => ContextExcerpt(
    title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
    body: LocalizedText.fromJson(json['body'] as Map<String, dynamic>),
  );
}

class TermHint {
  const TermHint({required this.word, required this.definition});
  final LocalizedText word;
  final LocalizedText definition;

  factory TermHint.fromJson(Map<String, dynamic> json) => TermHint(
    word: LocalizedText.fromJson(json['word'] as Map<String, dynamic>),
    definition: LocalizedText.fromJson(
      json['definition'] as Map<String, dynamic>,
    ),
  );
}

class QuestionItem {
  const QuestionItem({
    required this.id,
    required this.subject,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.context,
    this.term,
  });

  final String id;
  final String subject;
  final LocalizedText prompt;
  final List<LocalizedText> options;
  final int correctIndex;
  final LocalizedText explanation;
  final ContextExcerpt? context;
  final TermHint? term;

  factory QuestionItem.fromJson(Map<String, dynamic> json) => QuestionItem(
    id: json['id'] as String,
    subject: json['subject'] as String,
    prompt: LocalizedText.fromJson(json['prompt'] as Map<String, dynamic>),
    options: (json['options'] as List<dynamic>)
        .map((e) => LocalizedText.fromJson(e as Map<String, dynamic>))
        .toList(),
    correctIndex: json['correctIndex'] as int,
    explanation: LocalizedText.fromJson(
      json['explanation'] as Map<String, dynamic>,
    ),
    context: json['context'] == null
        ? null
        : ContextExcerpt.fromJson(json['context'] as Map<String, dynamic>),
    term: json['term'] == null
        ? null
        : TermHint.fromJson(json['term'] as Map<String, dynamic>),
  );
}

class LessonItem {
  const LessonItem({
    required this.id,
    required this.subject,
    required this.lessonNumber,
    required this.title,
    required this.questions,
  });

  final String id;
  final String subject;
  final int lessonNumber;
  final LocalizedText title;
  final List<QuestionItem> questions;

  Set<String> notes(String lang) {
    final notes = <String>{};
    for (final q in questions) {
      if (q.context != null) notes.add(q.context!.body.of(lang));
      if (subject == 'math') notes.add(q.prompt.of(lang));
      if (subject != 'reading' || q.context == null) {
        notes.add(q.explanation.of(lang));
      }
    }
    return notes;
  }

  factory LessonItem.fromJson(Map<String, dynamic> json) => LessonItem(
    id: json['id'] as String,
    subject: json['subject'] as String,
    lessonNumber: json['lessonNumber'] as int,
    title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
    questions: (json['questions'] as List<dynamic>)
        .map((e) => QuestionItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class LessonRecord {
  const LessonRecord({
    required this.bestCorrect,
    required this.total,
    required this.lastCorrect,
  });

  final int bestCorrect;
  final int total;
  final int lastCorrect;

  int get stars {
    if (total == 0) return 0;
    final ratio = bestCorrect / total;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.6) return 2;
    return 1;
  }

  Map<String, dynamic> toJson() => {
    'bestCorrect': bestCorrect,
    'total': total,
    'lastCorrect': lastCorrect,
  };

  factory LessonRecord.fromJson(Map<String, dynamic> json) => LessonRecord(
    bestCorrect: (json['bestCorrect'] as num?)?.toInt() ?? 0,
    total: (json['total'] as num?)?.toInt() ?? 5,
    lastCorrect: (json['lastCorrect'] as num?)?.toInt() ?? 0,
  );
}

class ExamResult {
  const ExamResult({
    required this.totalCorrect,
    required this.totalQuestions,
    required this.historyCorrect,
    required this.mathCorrect,
    required this.readingCorrect,
    required this.secondsSpent,
    required this.dateIso,
    required this.wrongIds,
    this.subjectTotals = const {},
    this.subjectSkipped = const {},
  });

  final int totalCorrect;
  final int totalQuestions;
  final int historyCorrect;
  final int mathCorrect;
  final int readingCorrect;
  final int secondsSpent;
  final String dateIso;
  final List<String> wrongIds;
  final Map<String, int> subjectTotals, subjectSkipped;
  int correctFor(String id) => switch (id) {
    'history' => historyCorrect,
    'math' => mathCorrect,
    'reading' => readingCorrect,
    _ => 0,
  };
  int incorrectFor(String id) =>
      (subjectTotals[id] ?? 0) - correctFor(id) - (subjectSkipped[id] ?? 0);
  int get skipped => subjectSkipped.values.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
    'totalCorrect': totalCorrect,
    'totalQuestions': totalQuestions,
    'historyCorrect': historyCorrect,
    'mathCorrect': mathCorrect,
    'readingCorrect': readingCorrect,
    'secondsSpent': secondsSpent,
    'dateIso': dateIso,
    'wrongIds': wrongIds,
    'subjectTotals': subjectTotals,
    'subjectSkipped': subjectSkipped,
  };

  factory ExamResult.fromJson(Map<String, dynamic> json) => ExamResult(
    totalCorrect: (json['totalCorrect'] as num?)?.toInt() ?? 0,
    totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 40,
    historyCorrect: (json['historyCorrect'] as num?)?.toInt() ?? 0,
    mathCorrect: (json['mathCorrect'] as num?)?.toInt() ?? 0,
    readingCorrect: (json['readingCorrect'] as num?)?.toInt() ?? 0,
    secondsSpent: (json['secondsSpent'] as num?)?.toInt() ?? 0,
    dateIso: json['dateIso'] as String? ?? '',
    subjectTotals: Map<String, int>.from(json['subjectTotals'] ?? {}),
    subjectSkipped: Map<String, int>.from(json['subjectSkipped'] ?? {}),
    wrongIds: (json['wrongIds'] as List<dynamic>? ?? []).cast<String>(),
  );
}
