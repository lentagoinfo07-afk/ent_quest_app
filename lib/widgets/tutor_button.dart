import 'package:flutter/material.dart';
import '../data/models.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../services/barys_tutor.dart';
import 'barys_mascot.dart';

class TutorButton extends StatelessWidget {
  const TutorButton(this.controller, this.task, {super.key});
  final QadamController controller;
  final TutorTask task;
  factory TutorButton.course(
    QadamController c,
    QuestionItem q, {
    bool reviewed = false,
    int? picked,
  }) {
    final lang = c.lang;
    return TutorButton(
      c,
      TutorTask(
        subject: q.subject,
        id: q.id,
        prompt: q.prompt.of(lang),
        lang: lang,
        correct: reviewed ? q.options[q.correctIndex].of(lang) : null,
        picked: reviewed && picked != null ? q.options[picked].of(lang) : null,
        explanation: reviewed ? q.explanation.of(lang) : null,
      ),
    );
  }
  Widget beside(Widget action, {bool iconOnly = false}) {
    if (!task.allowed) return action;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.mockExamActive) return action;
        return LayoutBuilder(
          builder: (context, bounds) {
            final compact =
                iconOnly ||
                bounds.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(14) > 16;
            return Row(
              children: [
                _button(context, footer: true, compact: compact),
                const SizedBox(width: 10),
                Expanded(child: action),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!task.allowed) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => controller.mockExamActive
          ? const SizedBox.shrink()
          : Align(alignment: Alignment.centerLeft, child: _button(context)),
    );
  }

  Widget _button(
    BuildContext context, {
    bool footer = false,
    bool compact = false,
  }) {
    final qc = context.qc;
    final title = task.reviewed
        ? task.tr('Барыспен талдау', 'Разобрать с Барысом', 'Review with Barys')
        : task.tr('Барыстан көмек', 'Помощь Барыса', 'Ask Barys');
    final short = task.reviewed
        ? task.tr('Талдау', 'Разбор', 'Review')
        : task.tr('Көмек', 'Помощь', 'Help');
    const mascot = BarysMascot(
      mood: BarysMood.greeting,
      interactive: false,
      animate: false,
      size: 34,
    );
    return Tooltip(
      message: title,
      excludeFromSemantics: true,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: footer ? qc.accentSoft : null,
          foregroundColor: qc.accentInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          minimumSize: Size(52, footer ? 50 : 44),
          padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
        ),
        onPressed: () {
          if (controller.mockExamActive) return;
          showModalBottomSheet<void>(
            context: context,
            elevation: 0,
            isScrollControlled: true,
            useSafeArea: true,
            constraints: const BoxConstraints(maxWidth: 460),
            backgroundColor: qc.canvas,
            builder: (_) => ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                if (!controller.mockExamActive) {
                  return _TutorPanel(controller, task);
                }
                return SafeArea(
                  child: ListTile(
                    leading: const Icon(Icons.lock_outline_rounded),
                    title: Text(
                      task.tr(
                        'Сынама ҰБТ аяқталған соң көмектесемін.',
                        'Помощь будет доступна после пробного ЕНТ.',
                        'Help is available after the mock exam.',
                      ),
                    ),
                    trailing: const CloseButton(),
                  ),
                );
              },
            ),
          );
        },
        child: Semantics(
          label: title,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mascot,
              if (!compact) ...[
                const SizedBox(width: 6),
                Text(
                  footer ? short : title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TutorPanel extends StatefulWidget {
  const _TutorPanel(this.controller, this.task);
  final QadamController controller;
  final TutorTask task;
  @override
  State<_TutorPanel> createState() => _TutorPanelState();
}

class _TutorPanelState extends State<_TutorPanel> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final messages = <(String, String)>[];
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void ask(String query, [HelpKind? kind]) {
    if (widget.controller.mockExamActive || query.trim().isEmpty) return;
    final task = widget.task;
    setState(
      () => messages.add((
        query.trim(),
        task.reply(kind ?? TutorIntent.classify(query)),
      )),
    );
    input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task, tr = task.tr, qc = context.qc;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    Widget bubble(String text, bool user) => Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: user ? qc.accentSoft : qc.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 15, height: 1.4, color: qc.ink),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .67,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const BarysMascot(mood: BarysMood.greeting, size: 44),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tr('Барыс AI', 'Барыс AI', 'Barys AI'),
                        style: TextStyle(
                          fontSize: 19,
                          color: qc.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    children: [
                      Text(
                        task.prompt,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      bubble(
                        task.reply(
                          task.reviewed ? HelpKind.review : HelpKind.hint,
                        ),
                        false,
                      ),
                      for (final (q, a) in messages) ...[
                        bubble(q, true),
                        bubble(a, false),
                      ],
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final kind in [
                        HelpKind.steps,
                        HelpKind.example,
                        HelpKind.concept,
                        HelpKind.hint,
                        if (task.reviewed) HelpKind.review,
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ActionChip(
                            elevation: 0,
                            pressElevation: 0,
                            label: Text(task.label(kind)),
                            onPressed: () => ask(task.label(kind), kind),
                          ),
                        ),
                    ],
                  ),
                ),
                TextField(
                  controller: input,
                  maxLength: 180,
                  textInputAction: TextInputAction.send,
                  onSubmitted: ask,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: tr(
                      'Мысалы, «Неден бастаймын?»',
                      'Например, «С чего начать?»',
                      'Try “first step”',
                    ),
                    filled: true,
                    fillColor: qc.surface,
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        Icons.arrow_upward_rounded,
                        color: qc.accentInk,
                      ),
                      onPressed: () => ask(input.text),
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
