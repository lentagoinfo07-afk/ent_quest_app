enum TutorAction { explain, mistake, example, quiz, summary, weak }

/// Persist the order and score with each turn so a mini-test can be resumed.
class QuizRound {
  const QuizRound(this.ids, {this.index = 0, this.score = 0});

  final List<String> ids;
  final int index, score;
  bool get isLast => index + 1 == ids.length;

  QuizRound next(bool correct) =>
      QuizRound(ids, index: index + 1, score: score + (correct ? 1 : 0));

  Map<String, dynamic> toJson() => {'ids': ids, 'index': index, 'score': score};

  factory QuizRound.fromJson(Map<String, dynamic> json) {
    final ids = List<String>.from(json['ids']);
    final int index = json['index'], score = json['score'];
    if (ids.length > 3 ||
        index < 0 ||
        index >= ids.length ||
        score < 0 ||
        score > index) {
      throw const FormatException('Invalid quiz progress');
    }
    return QuizRound(ids, index: index, score: score);
  }
}

class TutorQuiz {
  const TutorQuiz({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.passage,
    this.round,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? passage;
  final QuizRound? round;

  TutorQuiz forRound(QuizRound progress) {
    final order = List.generate(options.length, (i) => i)..shuffle();
    return TutorQuiz(
      prompt: prompt,
      options: [for (final i in order) options[i]],
      correctIndex: order.indexOf(correctIndex),
      explanation: explanation,
      passage: passage,
      round: progress,
    );
  }

  Map<String, dynamic> toJson() => {
    'prompt': prompt,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'passage': passage,
    'round': ?round?.toJson(),
  };

  factory TutorQuiz.fromJson(Map<String, dynamic> json) => TutorQuiz(
    prompt: json['prompt'],
    options: List<String>.from(json['options']),
    correctIndex: json['correctIndex'],
    explanation: json['explanation'],
    passage: json['passage'],
    round: json['round'] == null ? null : QuizRound.fromJson(json['round']),
  );
}

class TutorReply {
  const TutorReply({
    required this.text,
    this.source,
    this.topic,
    this.quiz,
    this.contextId,
    this.blocked = false,
  });

  final String text;
  final String? source, topic;
  final TutorQuiz? quiz;
  final String? contextId;
  final bool blocked;

  Map<String, dynamic> toJson() => {
    'text': text,
    'source': source,
    if (topic != null) 'topic': topic,
    'quiz': quiz?.toJson(),
    'contextId': contextId,
    'blocked': blocked,
  };

  factory TutorReply.fromJson(Map<String, dynamic> json) => TutorReply(
    text: json['text'],
    source: json['source'],
    topic: json['topic'],
    quiz: json['quiz'] == null ? null : TutorQuiz.fromJson(json['quiz']),
    contextId: json['contextId'],
    blocked: json['blocked'] == true,
  );
}
