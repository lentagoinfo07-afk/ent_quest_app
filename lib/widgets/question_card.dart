import 'package:flutter/material.dart';
import '../theme/qadam_theme.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.subject,
    required this.title,
    required this.prompt,
    this.action,
  });
  final String subject, title, prompt;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final tone = qc.subjectColor(subject);
    return Container(
      padding: EdgeInsets.fromLTRB(18, action == null ? 18 : 6, 12, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [qc.subjectSoft(subject), qc.surface],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: tone.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: tone, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Color.lerp(tone, qc.ink, .25),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?action,
            ],
          ),
          SizedBox(height: action == null ? 12 : 4),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              prompt,
              style: TextStyle(
                color: qc.ink,
                fontSize: 20,
                height: 1.36,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
