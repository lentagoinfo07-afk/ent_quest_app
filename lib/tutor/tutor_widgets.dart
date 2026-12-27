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
    required this.subject,
  });
  final bool kk, online;
  final VoidCallback chooseTopic;
  final String subject;
  @override
  Widget build(BuildContext context) {
    final text = switch (subject) {
      'history' => kk ? 'Тарихты бірге талдайық' : 'Разберём историю',
      'math' => kk ? 'Есепті бірге шығарайық' : 'Решим задачу',
      _ => kk ? 'Мәтінді бірге талдайық' : 'Разберём текст',
    };
    return SteppeLandscape(
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.maxWidth * .36;
          return Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xff073e36),
                        Color(0xf5095044),
                        Color(0x25075044),
                      ],
                      stops: [0, .47, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 3,
                bottom: 8,
                child: BarysMascot(mood: BarysMood.greeting, size: size),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18, 17, size - 2, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          online
                              ? Icons.cloud_done_outlined
                              : Icons.menu_book_rounded,
                          size: 16,
                          color: const Color(0xffc2efd9),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            online
                                ? (kk ? 'Онлайн көмек' : 'Онлайн-помощь')
                                : (kk ? 'Qadam сабақтары' : 'Уроки Qadam'),
                            style: const TextStyle(
                              color: Color(0xffd5f6e7),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: box.maxWidth < 310 ? 21 : 25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.7,
                        height: 1.12,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: chooseTopic,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 12,
                        ),
                        backgroundColor: const Color(0xffd6fa93),
                        foregroundColor: const Color(0xff103c2e),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              kk ? 'Тақырыпты таңда' : 'Выбрать тему',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 17),
                        ],
                      ),
                    ),
                  ],
                ),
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
          color: qc.surfaceSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            for (final id in const ['history', 'math', 'reading'])
              Expanded(
                flex: id == 'math' ? 4 : 3,
                child: Builder(
                  builder: (context) {
                    final selected = id == subject;
                    final color = qc.accentInk;
                    return Semantics(
                      selected: selected,
                      button: true,
                      child: InkWell(
                        onTap: onChange == null ? null : () => onChange!(id),
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 160),
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? qc.surface : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? qc.border : Colors.transparent,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: qc.accentInk,
                    fontWeight: FontWeight.w700,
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
    const order = [
      TutorAction.explain,
      TutorAction.quiz,
      TutorAction.example,
      TutorAction.summary,
      TutorAction.mistake,
      TutorAction.weak,
    ];
    Widget tile(TutorAction a) {
      final (icon, color, hint) = switch (a) {
        TutorAction.explain => (
          Icons.lightbulb_outline_rounded,
          qc.accentInk,
          kk ? 'Қарапайым тілмен' : 'Простыми словами',
        ),
        TutorAction.quiz => (
          Icons.fact_check_outlined,
          qc.math,
          kk ? 'Бір сұраққа жауап бер' : 'Один вопрос с разбором',
        ),
        TutorAction.example => (
          Icons.edit_note_rounded,
          qc.history,
          kk ? 'Шешу жолын көр' : 'Задача с решением',
        ),
        TutorAction.summary => (
          Icons.notes_rounded,
          qc.reading,
          kk ? 'Ең маңызды ойлар' : 'Главное по теме',
        ),
        TutorAction.mistake => (
          Icons.manage_search_rounded,
          qc.danger,
          kk ? 'Қай жерде қателестім?' : 'Где я ошибся?',
        ),
        TutorAction.weak => (
          Icons.insights_rounded,
          qc.accentInk,
          kk ? 'Нені қайталау керек?' : 'Что ещё повторить?',
        ),
      };
      return Material(
        color: qc.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null ? null : () => onTap!(a),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        color: color.withValues(alpha: .11),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.north_east_rounded,
                      size: 15,
                      color: qc.inkSubtle,
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  _actionLabel(a, kk),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: qc.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hint,
                  style: TextStyle(
                    color: qc.inkMuted,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!inline) {
      return Column(
        children: [
          for (int i = 0; i < order.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tile(order[i])),
                    const SizedBox(width: 10),
                    Expanded(child: tile(order[i + 1])),
                  ],
                ),
              ),
            ),
        ],
      );
    }
    Future<void> more() async {
      final action = await showModalBottomSheet<TutorAction>(
        context: context,
        backgroundColor: qc.canvas,
        showDragHandle: true,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kk ? 'Барыстан сұра' : 'Спросить Барыса',
                  style: TextStyle(
                    color: qc.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TutorTheme(
                  child: _Actions(kk: kk, onTap: (a) => Navigator.pop(ctx, a)),
                ),
              ],
            ),
          ),
        ),
      );
      if (action != null && context.mounted) onTap?.call(action);
    }

    Widget quick(String label, IconData icon, VoidCallback callback) =>
        Expanded(
          child: TextButton(
            onPressed: onTap == null ? null : callback,
            style: TextButton.styleFrom(
              backgroundColor: qc.accentSoft,
              foregroundColor: qc.accentInk,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              minimumSize: const Size(0, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 17),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          quick(
            _actionLabel(TutorAction.quiz, kk),
            Icons.fact_check_outlined,
            () => onTap?.call(TutorAction.quiz),
          ),
          const SizedBox(width: 9),
          quick(kk ? 'Тағы' : 'Ещё действия', Icons.grid_view_rounded, more),
        ],
      ),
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
        color: context.qc.accent,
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
          color: Colors.white,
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
          decoration: BoxDecoration(
            color: qc.surface,
            borderRadius: BorderRadius.circular(21),
          ),
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(15),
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
              const SizedBox(height: 12),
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
                Divider(height: 24, color: qc.border),
                ExpansionTile(
                  key: ValueKey(turn.reply.source),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 7),
                  minTileHeight: 36,
                  shape: const Border(),
                  collapsedShape: const Border(),
                  leading: Icon(
                    Icons.menu_book_outlined,
                    size: 19,
                    color: qc.accentInk,
                  ),
                  title: Text(
                    isKk ? 'Дереккөз' : 'Источник',
                    style: TextStyle(
                      color: qc.accentInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        turn.reply.source!,
                        style: TextStyle(
                          color: qc.inkMuted,
                          height: 1.45,
                          fontSize: 13,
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
