enum TutorAction { explain, mistake, example, quiz, summary, weak }

class TutorQuiz {
  const TutorQuiz({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.passage,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? passage;

  Map<String, dynamic> toJson() => {
    'prompt': prompt,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'passage': passage,
  };

  factory TutorQuiz.fromJson(Map<String, dynamic> json) => TutorQuiz(
    prompt: json['prompt'],
    options: List<String>.from(json['options']),
    correctIndex: json['correctIndex'],
    explanation: json['explanation'],
    passage: json['passage'],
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
