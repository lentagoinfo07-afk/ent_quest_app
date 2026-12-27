import '../widgets/subject_cover.dart';
import 'package:flutter/material.dart';
import '../widgets/lesson_video.dart';
import '../data/models.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';

class Study extends StatefulWidget {
  const Study({
    super.key,
    required this.lesson,
    required this.c,
    required this.media,
    required this.quiz,
  });
  final LessonItem lesson;
  final QadamController c;
  final Map<String, dynamic> media;
  final Widget quiz;
  @override
  State<Study> createState() => _StudyState();
}

class _StudyState extends State<Study> {
  String get lang => widget.c.lang;
  Map get info => widget.media[lang] as Map? ?? {};
  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    final count = l.questions.length;
    final description = (info['description'] as String? ?? '').trim();
    final blocks = <(String, String)>[];
    if (description.isNotEmpty) {
      for (final paragraph in description.split(RegExp(r'\n\s*\n'))) {
        final cut = paragraph.indexOf('\n');
        blocks.add(
          l.subject == 'math' && cut > 0 && cut < 64
              ? (paragraph.substring(0, cut), paragraph.substring(cut + 1))
              : ('', paragraph),
        );
      }
    } else if (l.subject == 'reading') {
      final seen = <String>{};
      for (final q in l.questions) {
        final passage = q.context;
        final body = passage?.body.of(lang) ?? q.explanation.of(lang);
        if (seen.add(body)) blocks.add((passage?.title.of(lang) ?? '', body));
      }
    } else {
      for (final text in l.notes(lang)) {
        blocks.add(('', text));
      }
    }

    return StudyPage(
      lang: lang,
      subject: l.subject,
      heading: l.title.of(lang),
      label: AppCopy.lessonNum(lang, l.lessonNumber),
      video: info['video'] ?? '',
      blocks: blocks,
      count: count,
      quiz: widget.quiz,
      passages: l.subject == 'reading' && description.isEmpty,
    );
  }
}

class StudyPage extends StatelessWidget {
  const StudyPage({
    super.key,
    required this.lang,
    required this.subject,
    required this.heading,
    required this.label,
    required this.video,
    required this.blocks,
    required this.count,
    required this.quiz,
    this.passages = false,
    this.repeat = false,
    this.afterNotes,
  });
  final String lang, subject, heading, video;
  final String label;
  final List<(String, String)> blocks;
  final int count;
  final Widget quiz;
  final Widget? afterNotes;
  final bool passages, repeat;
  String tr(String kk, String ru, String en) =>
      AppCopy.tr(lang, kk: kk, ru: ru, en: en);
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.subjectShort(lang, subject))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: qc.subjectColor(subject),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  heading,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.23,
                  ),
                ),
                const SizedBox(height: 18),
                LessonVideo(url: video, lang: lang, subject: subject),
                const SizedBox(height: 22),
                Text(
                  passages
                      ? tr(
                          blocks.length == 1
                              ? 'Оқылым мәтіні'
                              : 'Оқылым мәтіндері',
                          blocks.length == 1
                              ? 'Текст для чтения'
                              : 'Тексты для чтения',
                          blocks.length == 1
                              ? 'Reading passage'
                              : 'Reading passages',
                        )
                      : tr(
                          'Сабақ конспектісі',
                          'Конспект урока',
                          'Lesson notes',
                        ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                  ),
                ),
                for (final (title, body) in blocks)
                  Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: title.isEmpty
                        ? EdgeInsets.zero
                        : const EdgeInsets.all(16),
                    decoration: title.isEmpty
                        ? null
                        : BoxDecoration(
                            color: qc.surface,
                            border: Border.all(color: qc.border),
                            borderRadius: BorderRadius.circular(18),
                          ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (title.isNotEmpty && title != heading) ...[
                          Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              height: 1.3,
                              color: qc.subjectColor(subject),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        SelectableText(
                          body,
                          style: const TextStyle(fontSize: 16, height: 1.55),
                        ),
                      ],
                    ),
                  ),
                if (afterNotes != null) ...[
                  const SizedBox(height: 8),
                  afterNotes!,
                ],
                SizedBox(height: afterNotes == null ? 26 : 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: CustomPaint(
                    painter: SubjectCover(subject),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute<void>(builder: (_) => quiz),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 17, 12, 18),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: .67,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'Сабақ тесті',
                                    'Тест по уроку',
                                    'Lesson quiz',
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontSize: 21,
                                    height: 1.15,
                                    letterSpacing: -.4,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.fact_check_outlined,
                                      color: Color(0xffdcf8ec),
                                      size: 17,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        tr(
                                          '$count сұрақ',
                                          'Вопросов — $count',
                                          count == 1
                                              ? '1 question'
                                              : '$count questions',
                                        ),
                                        style: const TextStyle(
                                          color: Color(0xffdcf8ec),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xffd6fa93),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 13,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          repeat
                                              ? tr(
                                                  'Қайта тапсыру',
                                                  'Пройти ещё раз',
                                                  'Retry quiz',
                                                )
                                              : tr(
                                                  'Тестті бастау',
                                                  'Начать тест',
                                                  'Start quiz',
                                                ),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color: Color(0xff10392e),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 19,
                                        color: Color(0xff10392e),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
