import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/steppe_landscape.dart';
import 'tutor_history.dart';
import 'tutor_models.dart';
import 'tutor_service.dart';
import 'tutor_theme.dart';

part 'tutor_widgets.dart';
part 'tutor_sheets.dart';

class TutorScreen extends StatelessWidget {
  const TutorScreen({
    super.key,
    required this.controller,
    this.initialSubject,
    this.initialContext,
    this.picked,
    this.mistake = false,
  });

  final QadamController controller;
  final String? initialSubject, initialContext, picked;
  final bool mistake;

  @override
  Widget build(BuildContext context) => TutorTheme(child: _body());

  Widget _body() => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final kk = controller.lang == 'kk';
      if (controller.mockExamActive) {
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BarysMascot(
                  mood: BarysMood.sleeping,
                  size: 126,
                  interactive: false,
                ),
                const SizedBox(height: 20),
                Text(
                  kk ? 'Сынама ҰБТ жүріп жатыр' : 'Идёт пробное ЕНТ',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  kk
                      ? 'Тест аяқталғанда сұрақтарыңды бірге талдаймыз.'
                      : 'Когда закончишь тест, разберём вопросы вместе.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.qc.inkMuted, height: 1.4),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    controller.setTab(1);
                    if (initialContext != null) {
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    }
                  },
                  icon: const Icon(Icons.assignment_outlined),
                  label: Text(kk ? 'Тестке оралу' : 'Вернуться к тесту'),
                ),
              ],
            ),
          ),
        );
      }
      return _Chat(
        key: ValueKey((controller.tutorOwner, controller.lang)),
        screen: this,
        owner: controller.tutorOwner,
      );
    },
  );
}

class _Chat extends StatefulWidget {
  const _Chat({super.key, required this.screen, required this.owner});
  final TutorScreen screen;
  final String owner;
  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  QadamController get c => widget.screen.controller;
  TutorHistory get history => c.tutorHistory;
  String get owner => widget.owner;
  late final service = TutorService(c);
  final input = TextEditingController();
  final scroll = ScrollController();
  final lastTurnKey = GlobalKey();
  late String lang = c.lang == 'kk' ? 'kk' : 'ru';
  late String subject = widget.screen.initialSubject ?? c.activeSubject;
  late String? focusId = widget.screen.initialContext;
  String? topicLabel;
  String? pending;
  String? error;
  VoidCallback? retry;
  bool get kk => lang == 'kk';
  bool get busy => pending != null;
  bool get contextual => widget.screen.initialContext != null;
  bool get valid => mounted && c.tutorOwner == owner && !c.mockExamActive;
  String thread = DateTime.now().microsecondsSinceEpoch.toString();
  List<TutorTurn> get turns =>
      history.turns(owner).where((t) => t.thread == thread).toList();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!valid) return;
      await history.load(owner);
      if (!valid) return;
      if (contextual) {
        await send(
          widget.screen.mistake ? TutorAction.mistake : TutorAction.explain,
          picked: widget.screen.picked,
        );
      }
    });
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void start({String? nextSubject, String? topic, String? label}) {
    if (busy) return;
    FocusScope.of(context).unfocus();
    input.clear();
    setState(() {
      subject = nextSubject ?? subject;
      thread = DateTime.now().microsecondsSinceEpoch.toString();
      focusId = topic;
      topicLabel = label;
      error = null;
    });
  }

  // Show the question before the answer choices even on short displays.
  void revealLastTurn() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = lastTurnKey.currentContext;
      if (!mounted || target == null || !scroll.hasClients) return;
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void revealEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 230),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> send(
    TutorAction action, {
    String? message,
    String? picked,
    QuizRound? round,
  }) async {
    if (!valid || busy || !history.loaded(owner)) return;
    final text = message?.trim() ?? '';
    if (message != null && text.isEmpty) return;
    FocusScope.of(context).unfocus();
    if (message != null) input.clear();
    final question = round != null
        ? (kk ? 'Келесі сұрақ' : 'Следующий вопрос')
        : text.isNotEmpty
        ? text
        : _actionLabel(action, kk);
    final previous = turns.lastOrNull;
    final repeat = previous?.action == action && text.isEmpty;
    final variation =
        repeat && (action == TutorAction.quiz || action == TutorAction.example)
        ? 1
        : 0;
    setState(() {
      pending = question;
      error = null;
      retry = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && busy) revealEnd();
    });
    try {
      final turn = await service.ask(
        owner: owner,
        thread: thread,
        subject: subject,
        lang: lang,
        action: action,
        question: question,
        message: text,
        topic: topicLabel,
        contextId: focusId,
        picked: picked,
        variation: variation,
        round: round,
      );
      if (!valid || turn == null) return;
      if (!turn.reply.blocked && turn.reply.contextId != null) {
        focusId = turn.reply.contextId;
        topicLabel = topicName(turn) ?? topicLabel;
      }
      await history.add(owner, turn);
    } on TutorUnavailable catch (e) {
      if (!valid) return;
      error = switch (e.reason) {
        'daily_limit' =>
          kk
              ? 'Бүгінгі сұрау лимиті таусылды. Лимит Астана уақытымен сағат 05:00-де жаңарады.'
              : 'Дневной лимит исчерпан. Он обновится в 05:00 по времени Астаны.',
        'minute_limit' =>
          kk
              ? 'Бір минутта тым көп сұрау жібердің. Бір минуттан кейін қайталап көр.'
              : 'Слишком много запросов. Повтори через минуту.',
        'quota' => kk ? 'Сұрау лимитіне жеттің.' : 'Лимит запросов исчерпан.',
        'auth' => kk ? 'Аккаунтыңа қайта кір.' : 'Войди в аккаунт заново.',
        _ =>
          kk
              ? 'Барыс қазір жауап бере алмады.'
              : 'Барыс сейчас не смог ответить.',
      };
      if (message != null && input.text.isEmpty) input.text = text;
      if (e.reason == 'daily_limit' || e.reason == 'auth') return;
      retry = () => send(
        action,
        message: message == null ? null : input.text,
        picked: picked,
        round: round,
      );
    } catch (_) {
      if (!valid) return;
      error = kk
          ? 'Жауапты алу мүмкін болмады. Қайта көр.'
          : 'Не удалось получить ответ. Попробуй ещё раз.';
      if (message != null && input.text.isEmpty) input.text = text;
    } finally {
      if (mounted) {
        setState(() => pending = null);
        revealLastTurn();
      }
    }
  }

  String? topicName(TutorTurn? turn) {
    final reply = turn?.reply;
    if (reply == null) return null;
    final lesson = c.content!.byQuestion[reply.contextId];
    if (lesson != null) return lesson.title.of(lang);
    if (reply.topic != null) return reply.topic;
    if (reply.contextId?.startsWith('h5:') == true) {
      final first = reply.text.split('\n').first;
      if (first.startsWith('§')) return first;
      return reply.source?.split(' · ').take(2).join(' · ');
    }
    return null;
  }

  Future<void> quickAction(TutorAction action) async {
    if (focusId == null &&
        [
          TutorAction.explain,
          TutorAction.summary,
          TutorAction.example,
        ].contains(action)) {
      await chooseTopic(action);
    } else {
      await send(action);
    }
  }

  Future<void> chooseTopic([TutorAction action = TutorAction.explain]) async {
    FocusScope.of(context).unfocus();
    final choice = await _pickTopic(context, c, subject, lang);
    if (!valid || choice == null) return;
    start(topic: choice.$1, label: choice.$2);
    await send(action);
  }

  Future<void> showHistory() async {
    FocusScope.of(context).unfocus();
    final item = await _pickThread(context, history, owner, kk);
    if (!valid) return;
    if (item == null) {
      if (history.turns(owner).isEmpty && focusId != null) start();
      return;
    }
    input.clear();
    setState(() {
      thread = item.thread;
      lang = item.lang;
      subject = item.subject;
      final last = turns.where((t) => t.reply.contextId != null).lastOrNull;
      focusId = last?.reply.contextId;
      topicLabel = topicName(last);
      error = null;
    });
    revealLastTurn();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: history,
    builder: (context, _) {
      final qc = context.qc;
      final items = turns;
      final ready = history.loaded(owner) && !busy;
      final empty = items.isEmpty && !busy;
      final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
      final compact = keyboard || MediaQuery.sizeOf(context).height < 630;
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(contextual ? 0 : 16, 4, 8, 4),
            child: Row(
              children: [
                if (contextual) const BackButton(),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Барыс AI',
                      style: TextStyle(
                        fontSize: 25,
                        letterSpacing: -.8,
                        fontWeight: FontWeight.w800,
                        color: qc.ink,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 32),
                    backgroundColor: qc.surfaceSoft,
                    foregroundColor: qc.accentInk,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: ready
                      ? () => setState(() {
                          lang = kk ? 'ru' : 'kk';
                          topicLabel = topicName(turns.lastOrNull);
                        })
                      : null,
                  child: Text(
                    kk ? 'ҚАЗ' : 'РУС',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: kk ? 'Диалогтар' : 'История чатов',
                  onPressed: ready ? showHistory : null,
                  icon: const Icon(Icons.history_rounded),
                ),
                IconButton(
                  tooltip: kk ? 'Жаңа диалог' : 'Новый чат',
                  onPressed: ready ? () => start() : null,
                  icon: const Icon(Icons.add_comment_outlined),
                ),
              ],
            ),
          ),
          if (!compact || (empty && !keyboard)) ...[
            _Subjects(
              subject: subject,
              lang: lang,
              onChange: ready
                  ? (id) {
                      if (id != subject) start(nextSubject: id);
                    }
                  : null,
            ),
            if (empty) const SizedBox(height: 8),
          ],
          if (!empty &&
              !keyboard &&
              !contextual &&
              focusId != null &&
              c.supabase.tutorAvailable)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.forum_outlined, size: 18),
                onPressed: ready ? () => start() : null,
                label: Text(kk ? 'Жалпы чатқа өту' : 'Перейти в общий чат'),
              ),
            ),
          if (!empty && !keyboard)
            _TopicRow(
              label: topicLabel ?? (kk ? 'Тақырыпты таңда' : 'Выбрать тему'),
              onTap: ready ? chooseTopic : null,
            ),
          Expanded(
            child: !history.loaded(owner)
                ? const Center(child: CircularProgressIndicator())
                : empty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Greeting(
                          kk: kk,
                          online: c.supabase.tutorAvailable,
                          subject: subject,
                          chooseTopic: chooseTopic,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          kk ? 'Қалай көмектесейін?' : 'Чем помочь?',
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.25,
                            letterSpacing: -.4,
                            fontWeight: FontWeight.w700,
                            color: qc.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _Actions(kk: kk, onTap: quickAction),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    controller: scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final t in items)
                          _TurnView(
                            key: t == items.last ? lastTurnKey : ValueKey(t),
                            turn: t,
                            onNext: t == items.last && ready
                                ? (round) =>
                                      send(TutorAction.quiz, round: round)
                                : null,
                            onAnswer: (i) async {
                              if (!valid || t.selected != null) return;
                              await history.select(owner, t, i);
                              if (mounted && t == items.last) revealEnd();
                            },
                          ),
                        if (busy) ...[
                          _QuestionBubble(text: pending!),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      kk
                                          ? 'Барыс жауап дайындап жатыр…'
                                          : 'Барыс готовит ответ…',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(error!, style: TextStyle(color: qc.danger)),
                  ),
                  if (retry != null)
                    TextButton(
                      onPressed: ready ? retry : null,
                      child: Text(kk ? 'Қайталау' : 'Повторить'),
                    ),
                ],
              ),
            ),
          if (!empty && !keyboard)
            _Actions(kk: kk, onTap: ready ? quickAction : null, inline: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: input,
              maxLength: 600,
              minLines: 1,
              maxLines: 3,
              enabled: ready,
              textInputAction: TextInputAction.send,
              onTap: revealEnd,
              onSubmitted: (s) => send(TutorAction.explain, message: s),
              decoration: InputDecoration(
                filled: true,
                fillColor: qc.surface,
                counterText: '',
                hintText:
                    !contextual && focusId == null && c.supabase.tutorAvailable
                    ? (kk
                          ? 'Кез келген сұрағыңды қой…'
                          : 'Спроси о чём угодно…')
                    : (kk ? 'Сұрағыңды жаз…' : 'Напиши свой вопрос…'),
                hintStyle: TextStyle(color: qc.inkMuted),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(19),
                  borderSide: BorderSide(color: qc.borderStrong),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(19),
                ),
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(5),
                  child: IconButton.filled(
                    tooltip: kk ? 'Жіберу' : 'Отправить',
                    style: IconButton.styleFrom(
                      backgroundColor: qc.accentInk,
                      foregroundColor: qc.canvas,
                    ),
                    onPressed: ready
                        ? () => send(TutorAction.explain, message: input.text)
                        : null,
                    icon: const Icon(Icons.send_rounded, size: 22),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
