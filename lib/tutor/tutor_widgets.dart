part of 'tutor_screen.dart';

String _actionLabel(TutorAction action, bool kk) => switch (action) {
  TutorAction.explain => kk ? 'Түсіндір' : 'Объясни тему',
  TutorAction.mistake => kk ? 'Қатемді талда' : 'Разбери ошибку',
  TutorAction.example => kk ? 'Мысал келтір' : 'Приведи пример',
  TutorAction.quiz => kk ? 'Мені тексер' : 'Проверь меня',
  TutorAction.summary => kk ? 'Қысқаша конспект' : 'Краткий конспект',
  TutorAction.weak => kk ? 'Әлсіз тұстарым' : 'Слабые темы',
};

class _Greeting extends StatelessWidget {
  const _Greeting({required this.kk, required this.online});
  final bool kk, online;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: qc.accentSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kk ? 'Сәлем! Мен Барыспын.' : 'Привет! Я Барыс.',
                    style: TextStyle(
                      fontSize: 21,
                      height: 1.12,
                      letterSpacing: -.45,
                      fontWeight: FontWeight.w800,
                      color: qc.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kk
                        ? 'Сұрағыңды жаз немесе тақырыпты бірге таңдайық.'
                        : 'Задай вопрос или выбери тему. Разберём её по шагам.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.32,
                      color: qc.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        online
                            ? Icons.cloud_done_outlined
                            : Icons.menu_book_rounded,
                        size: 15,
                        color: qc.accentInk,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          online
                              ? (kk ? 'Онлайн көмек' : 'Онлайн-помощь')
                              : (kk ? 'Qadam оқу базасы' : 'Материалы Qadam'),
                          style: TextStyle(
                            color: qc.accentInk,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const BarysMascot(mood: BarysMood.greeting, size: 104),
          ],
        ),
      ),
    );
  }
}

class _Subjects extends StatelessWidget {
  const _Subjects({
    required this.subject,
    required this.lang,
    required this.onChange,
  });
  final String subject, lang;
  final ValueChanged<String>? onChange;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final id in ['history', 'math', 'reading']) ...[
            if (id != 'history') const SizedBox(width: 6),
            Expanded(
              child: Builder(
                builder: (context) {
                  final selected = subject == id;
                  final color = qc.subjectColor(id);
                  return Semantics(
                    selected: selected,
                    button: true,
                    child: Material(
                      color: selected ? qc.subjectSoft(id) : qc.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: selected ? color : qc.border,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: onChange == null ? null : () => onChange!(id),
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 61,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                switch (id) {
                                  'history' => Icons.account_balance_rounded,
                                  'math' => Icons.calculate_rounded,
                                  _ => Icons.auto_stories_rounded,
                                },
                                size: 21,
                                color: color,
                              ),
                              const SizedBox(height: 3),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    AppCopy.subjectShort(lang, id),
                                    style: TextStyle(
                                      color: qc.ink,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w500,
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
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.label,
    required this.onTap,
    this.inset = true,
  });
  final String label;
  final VoidCallback? onTap;
  final bool inset;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset ? 14 : 0),
      child: Material(
        color: qc.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: qc.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(
                  Icons.library_books_outlined,
                  size: 21,
                  color: qc.accentInk,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: qc.ink,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: qc.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.kk, required this.onTap, this.inline = false});
  final bool kk, inline;
  final ValueChanged<TutorAction>? onTap;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    Widget button(TutorAction action) {
      final (icon, color, soft) = switch (action) {
        TutorAction.explain => (
          Icons.lightbulb_outline_rounded,
          qc.amber,
          qc.amberSoft,
        ),
        TutorAction.mistake => (
          Icons.manage_search_rounded,
          qc.danger,
          qc.dangerSoft,
        ),
        TutorAction.example => (Icons.edit_note_rounded, qc.math, qc.mathSoft),
        TutorAction.quiz => (
          Icons.fact_check_outlined,
          qc.accent,
          qc.accentSoft,
        ),
        TutorAction.summary => (
          Icons.notes_rounded,
          qc.reading,
          qc.readingSoft,
        ),
        TutorAction.weak => (
          Icons.insights_rounded,
          qc.history,
          qc.historySoft,
        ),
      };
      final text = Text(
        _actionLabel(action, kk),
        style: TextStyle(
          fontSize: inline ? 13 : 14,
          fontWeight: FontWeight.w600,
          color: qc.ink,
          height: 1.2,
        ),
      );
      return Material(
        color: qc.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: qc.border),
          borderRadius: BorderRadius.circular(inline ? 20 : 16),
        ),
        child: InkWell(
          onTap: onTap == null ? null : () => onTap!(action),
          borderRadius: BorderRadius.circular(inline ? 20 : 16),
          child: Container(
            constraints: BoxConstraints(minHeight: inline ? 40 : 68),
            padding: EdgeInsets.symmetric(
              horizontal: inline ? 12 : 10,
              vertical: 7,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (inline)
                  Icon(icon, color: color, size: 17)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: soft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(icon, size: 20, color: color),
                    ),
                  ),
                const SizedBox(width: 8),
                if (inline) text else Expanded(child: text),
              ],
            ),
          ),
        ),
      );
    }

    if (inline) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (final action in TutorAction.values)
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: button(action),
              ),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final single =
            box.maxWidth < 285 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        return Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final action in TutorAction.values)
              SizedBox(
                width: single ? box.maxWidth : (box.maxWidth - 9) / 2,
                child: button(action),
              ),
          ],
        );
      },
    );
  }
}

class _QuestionBubble extends StatelessWidget {
  const _QuestionBubble({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      margin: const EdgeInsets.only(left: 36, top: 4, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      decoration: BoxDecoration(
        color: context.qc.accentSoft,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          height: 1.32,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _TurnView extends StatelessWidget {
  const _TurnView({required this.turn, required this.onAnswer});
  final TutorTurn turn;
  final ValueChanged<int> onAnswer;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final quiz = turn.reply.quiz;
    final selected = turn.selected;
    final isKk = turn.lang == 'kk';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _QuestionBubble(text: turn.question),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: qc.surface,
            border: Border.all(color: qc.border),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset(
                    BarysMascot.assetFor(
                      selected != null && selected == quiz?.correctIndex
                          ? BarysMood.celebrating
                          : BarysMood.greeting,
                    ),
                    width: 34,
                    height: 34,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Барыс AI',
                    style: TextStyle(
                      color: qc.accentInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  if (turn.online)
                    Icon(
                      Icons.cloud_done_outlined,
                      color: qc.inkMuted,
                      size: 17,
                    ),
                ],
              ),
              const SizedBox(height: 7),
              SelectableText(
                turn.reply.text,
                style: TextStyle(height: 1.42, fontSize: 15, color: qc.ink),
              ),
              if (quiz != null) ...[
                if (quiz.passage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    quiz.passage!,
                    style: TextStyle(height: 1.4, color: qc.inkMuted),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  quiz.prompt,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                for (final (i, label) in quiz.options.indexed)
                  Builder(
                    builder: (context) {
                      final correct =
                          selected != null && i == quiz.correctIndex;
                      final wrong = selected == i && !correct;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: OutlinedButton(
                          onPressed: selected == null
                              ? () => onAnswer(i)
                              : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: qc.ink,
                            disabledForegroundColor: qc.ink,
                            disabledBackgroundColor: correct
                                ? qc.accentSoft
                                : wrong
                                ? qc.dangerSoft
                                : qc.surfaceSoft,
                            side: BorderSide(
                              color: correct
                                  ? qc.accent
                                  : wrong
                                  ? qc.danger
                                  : qc.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            minimumSize: const Size.fromHeight(46),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (correct || wrong)
                                Icon(
                                  correct
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                  color: correct ? qc.accent : qc.danger,
                                  size: 19,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                if (selected != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    selected == quiz.correctIndex
                        ? (isKk ? 'Дұрыс!' : 'Верно!')
                        : (isKk
                              ? 'Дұрыс жауапты талдайық'
                              : 'Разберём верный ответ'),
                    style: TextStyle(
                      color: selected == quiz.correctIndex
                          ? qc.accentInk
                          : qc.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(quiz.explanation, style: const TextStyle(height: 1.35)),
                ],
              ],
              if (turn.reply.source != null) ...[
                const SizedBox(height: 13),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 16,
                      color: qc.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        turn.reply.source!,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: qc.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
