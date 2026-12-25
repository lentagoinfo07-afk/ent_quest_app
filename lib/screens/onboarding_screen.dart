import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/steppe.dart';
import '../widgets/tactile_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
    required this.onStartGuestLesson,
  });

  final QadamController controller;
  final VoidCallback onStartGuestLesson;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0; // 0: language, 1: daily goal

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = widget.controller;
    final lang = c.lang;

    final wide = MediaQuery.sizeOf(context).width >= 880;
    final form = SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!wide) ...[
              SizedBox(height: 154, child: Steppe(goal: _step == 1)),
              const SizedBox(height: 18),
            ],
            Row(
              children: [
                if (_step == 1)
                  IconButton(
                    onPressed: () => setState(() => _step = 0),
                    icon: const Icon(Icons.arrow_back_rounded),
                  )
                else
                  const SizedBox(width: 40),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _step == 0 ? 0.5 : 1.0,
                      minHeight: 10,
                      backgroundColor: qc.surfaceSoft,
                      valueColor: AlwaysStoppedAnimation(qc.accent),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Qadam',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: qc.accent,
                fontSize: 24,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              _step == 0
                  ? AppCopy.tr(
                      lang,
                      kk: 'Оқу тілін таңдаңыз',
                      ru: 'Выберите язык обучения',
                      en: 'Choose your study language',
                    )
                  : AppCopy.tr(
                      lang,
                      kk: 'Күндік мақсатыңыз қандай?',
                      ru: 'Какая у вас цель на день?',
                      en: 'What is your daily goal?',
                    ),
              style: TextStyle(
                fontSize: wide ? 36 : 27,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                height: 1.18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _step == 0
                  ? AppCopy.tr(
                      lang,
                      kk: '3 міндетті пән: Тарих (20), Математика (10), Оқу (10).',
                      ru: 'Подготовка к ЕНТ по истории Казахстана, математической грамотности и чтению.',
                      en: '3 mandatory subjects: History (20), Math (10), Reading (10).',
                    )
                  : AppCopy.tr(
                      lang,
                      kk: 'Күнде аз-аздан оқып, серияны сақтаңыз.',
                      ru: 'Занимайтесь понемногу каждый день и держите серию.',
                      en: 'Practice a little each day to keep your streak.',
                    ),
              style: TextStyle(fontSize: 15, color: qc.inkMuted, height: 1.4),
            ),
            const SizedBox(height: 28),
            if (_step == 0)
              Column(
                children: [
                  _ChoiceTile(
                    title: 'Қазақша',
                    subtitle: 'ҚАЗ',
                    selected: lang == 'kk',
                    onTap: () => c.setLanguage('kk'),
                  ),
                  const SizedBox(height: 12),
                  _ChoiceTile(
                    title: 'Русский',
                    subtitle: 'РУС',
                    selected: lang == 'ru',
                    onTap: () => c.setLanguage('ru'),
                  ),
                  const SizedBox(height: 12),
                  _ChoiceTile(
                    title: 'English',
                    subtitle: 'ENG',
                    selected: lang == 'en',
                    onTap: () => c.setLanguage('en'),
                  ),
                ],
              )
            else
              Column(
                children: [
                  for (final goal in const [
                    (5, '3 мин', '3 min'),
                    (10, '6 мин', '6 min'),
                    (15, '10 мин', '10 min'),
                  ]) ...[
                    _ChoiceTile(
                      title: AppCopy.tr(
                        lang,
                        kk: '${goal.$1} сұрақ / күн',
                        ru: '${goal.$1} вопросов в день',
                        en: '${goal.$1} questions / day',
                      ),
                      subtitle: AppCopy.tr(
                        lang,
                        kk: goal.$2,
                        ru: goal.$2,
                        en: goal.$3,
                      ),
                      selected: c.dailyGoal == goal.$1,
                      onTap: () => c.setDailyGoal(goal.$1),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            const SizedBox(height: 24),
            if (_step == 0)
              TactileButton(
                backgroundColor: qc.accent,
                lipColor: qc.accentLip,
                onPressed: () => setState(() => _step = 1),
                child: Text(
                  AppCopy.tr(
                    lang,
                    kk: 'Жалғастыру',
                    ru: 'Продолжить',
                    en: 'Continue',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else ...[
              TactileButton(
                backgroundColor: qc.accent,
                lipColor: qc.accentLip,
                onPressed: () {
                  c.completeOnboarding();
                  widget.onStartGuestLesson();
                },
                child: Text(
                  AppCopy.tr(
                    lang,
                    kk: 'Алғашқы сабақты бастау',
                    ru: 'Начать первый урок',
                    en: 'Start first lesson',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => c.completeOnboarding(),
                child: Text(
                  AppCopy.tr(
                    lang,
                    kk: 'Кейінірек, картаны ашу',
                    ru: 'Позже, перейти к пути',
                    en: 'Skip to path',
                  ),
                  style: TextStyle(
                    color: qc.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160, maxHeight: 820),
            child: wide
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Row(
                      children: [
                        Expanded(child: Steppe(goal: _step == 1)),
                        const SizedBox(width: 52),
                        Expanded(child: form),
                      ],
                    ),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: form,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Semantics(
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: selected ? qc.accentSoft : qc.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? qc.accent : qc.border,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: qc.ink,
                    ),
                  ),
                ),
                Text(subtitle, style: monoStyle(size: 12, color: qc.inkMuted)),
                const SizedBox(width: 14),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? qc.accent : qc.borderStrong,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
