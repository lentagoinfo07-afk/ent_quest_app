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
  const _Greeting({
    required this.kk,
    required this.online,
    required this.chooseTopic,
  });
  final bool kk, online;
  final VoidCallback chooseTopic;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SteppeLandscape(
      child: LayoutBuilder(
        builder: (context, box) {
          final small = box.maxWidth < 340;
          final figure = (box.maxWidth * .38).clamp(95.0, 146.0);
          return Stack(
            alignment: Alignment.centerRight,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  small ? 16 : 20,
                  20,
                  figure + 12,
                  22,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          online
                              ? Icons.cloud_done_outlined
                              : Icons.auto_stories_outlined,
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
                              fontSize: 12,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: qc.accentInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      kk ? 'Бүгін не\nүйренеміз?' : 'Что сегодня\nразберём?',
                      style: TextStyle(
                        fontSize: small ? 23 : 27,
                        height: 1.05,
                        letterSpacing: -.9,
                        fontWeight: FontWeight.w700,
                        color: qc.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        foregroundColor: dark ? qc.canvas : Colors.white,
                        backgroundColor: dark ? qc.accentInk : qc.accent,
                        padding: EdgeInsets.symmetric(
                          horizontal: small ? 12 : 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: chooseTopic,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              kk ? 'Тақырыпты таңда' : 'Выбрать тему',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (!small) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded, size: 17),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 6,
                right: 8,
                child: BarysMascot(mood: BarysMood.greeting, size: figure),
              ),
            ],
          );
        },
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
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: qc.border)),
        ),
        child: Row(
          children: [
            for (final id in const ['history', 'math', 'reading'])
              Expanded(
                flex: id == 'math' ? 4 : 3,
                child: Builder(
                  builder: (context) {
                    final selected = id == subject;
                    final color = qc.subjectColor(id);
                    return Semantics(
                      selected: selected,
                      button: true,
                      child: InkWell(
                        onTap: onChange == null ? null : () => onChange!(id),
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 160),
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: selected ? color : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    switch (id) {
                                      'history' =>
                                        Icons.account_balance_rounded,
                                      'math' => Icons.calculate_rounded,
                                      _ => Icons.auto_stories_rounded,
                                    },
                                    size: 18,
                                    color: selected ? color : qc.inkSubtle,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    AppCopy.subjectShort(lang, id),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected ? qc.ink : qc.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 18, color: qc.accentInk),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: qc.accentInk,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: qc.inkMuted),
            ],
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
      final icon = switch (action) {
        TutorAction.explain => Icons.lightbulb_outline_rounded,
        TutorAction.mistake => Icons.manage_search_rounded,
        TutorAction.example => Icons.edit_note_rounded,
        TutorAction.quiz => Icons.fact_check_outlined,
        TutorAction.summary => Icons.notes_rounded,
        TutorAction.weak => Icons.insights_rounded,
      };
      final label = Text(
        _actionLabel(action, kk),
        style: TextStyle(
          color: qc.ink,
          fontSize: inline ? 13 : 16,
          height: 1.24,
          fontWeight: FontWeight.w500,
        ),
      );
      return Material(
        color: inline ? qc.surfaceSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(inline ? 18 : 10),
        child: InkWell(
          onTap: onTap == null ? null : () => onTap!(action),
          borderRadius: BorderRadius.circular(inline ? 18 : 10),
          child: Container(
            constraints: BoxConstraints(minHeight: inline ? 40 : 52),
            padding: EdgeInsets.symmetric(
              horizontal: inline ? 12 : 4,
              vertical: 8,
            ),
            child: Row(
              mainAxisSize: inline ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(icon, size: inline ? 18 : 22, color: qc.accentInk),
                SizedBox(width: inline ? 8 : 16),
                if (inline)
                  label
                else ...[
                  Expanded(child: label),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 21,
                    color: qc.inkSubtle,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (inline) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 8,
          children: TutorAction.values.map(button).toList(),
        ),
      );
    }
    return Column(
      children: [
        for (final action in TutorAction.values) ...[
          if (action != TutorAction.values.first)
            Divider(height: 1, thickness: .75, indent: 42, color: qc.border),
          button(action),
        ],
      ],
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
  const _TurnView({
    super.key,
    required this.turn,
    required this.onAnswer,
    this.onNext,
  });
  final TutorTurn turn;
  final ValueChanged<int> onAnswer;
  final ValueChanged<QuizRound>? onNext;
  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final quiz = turn.reply.quiz;
    final round = quiz?.round;
    final selected = turn.selected;
    final isKk = turn.lang == 'kk';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _QuestionBubble(text: turn.question),
        Container(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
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
                style: TextStyle(height: 1.42, fontSize: 16, color: qc.ink),
              ),
              if (quiz != null) ...[
                if (round != null)
                  Text(
                    '${round.index + 1} / ${round.ids.length}',
                    style: TextStyle(color: qc.accentInk),
                  ),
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
                  if (round != null && round.isLast)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        '${isKk ? "Нәтиже" : "Результат"} · ${round.score + (selected == quiz.correctIndex ? 1 : 0)} / ${round.ids.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: qc.accentInk,
                        ),
                      ),
                    )
                  else if (round != null && onNext != null)
                    TextButton(
                      onPressed: () =>
                          onNext!(round.next(selected == quiz.correctIndex)),
                      child: Text(isKk ? 'Келесі сұрақ' : 'Следующий вопрос'),
                    ),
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
