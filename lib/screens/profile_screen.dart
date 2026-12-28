import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';
import '../widgets/tactile_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});
  final QadamController controller;

  Future<void> _confirmResetOrDelete(BuildContext context) async {
    final c = controller;
    final lang = c.lang;
    final isSignedIn = c.supabase.isSignedIn;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isSignedIn
              ? AppCopy.tr(
                  lang,
                  kk: 'Аккаунтты жою',
                  ru: 'Удалить аккаунт',
                  en: 'Delete account',
                )
              : AppCopy.tr(
                  lang,
                  kk: 'Прогресті тазалау',
                  ru: 'Сбросить прогресс',
                  en: 'Reset progress',
                ),
        ),
        content: Text(
          isSignedIn
              ? AppCopy.tr(
                  lang,
                  kk: 'Аккаунт пен барлық прогресс толық өшіріледі.',
                  ru: 'Аккаунт и весь облачный прогресс будут удалены.',
                  en: 'Your account and all saved progress will be deleted.',
                )
              : AppCopy.tr(
                  lang,
                  kk: 'Осы құрылғыдағы прогресс тазаланады.',
                  ru: 'Локальный прогресс на этом устройстве будет сброшен.',
                  en: 'Local progress on this device will be cleared.',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              AppCopy.tr(lang, kk: 'Болдырмау', ru: 'Отмена', en: 'Cancel'),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.qc.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              AppCopy.tr(lang, kk: 'Жою', ru: 'Удалить', en: 'Delete'),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final owner = c.tutorOwner;
    if (isSignedIn) {
      await c.supabase.deleteAccount();
    }
    await c.resetAllProgress(historyOwner: owner);
  }

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = controller;
    final lang = c.lang;
    final isSignedIn = c.supabase.isSignedIn;
    final doneCount = c.completedLessons.length;
    final hasPerfect = c.completedLessons.values.any(
      (r) => r.bestCorrect == r.total,
    );

    final achievements = [
      (
        AppCopy.tr(
          lang,
          kk: 'Алғашқы қадам',
          ru: 'Первый шаг',
          en: 'First step',
        ),
        Icons.star_rounded,
        doneCount >= 1,
      ),
      (
        AppCopy.tr(
          lang,
          kk: '3 күн қатарынан',
          ru: '3 дня подряд',
          en: '3-day streak',
        ),
        Icons.local_fire_department_rounded,
        c.streak >= 3,
      ),
      (
        AppCopy.tr(
          lang,
          kk: '5/5 дәлдік',
          ru: '5/5 без ошибок',
          en: 'Perfect 5/5',
        ),
        Icons.shield_rounded,
        hasPerfect,
      ),
      (
        AppCopy.tr(
          lang,
          kk: 'Барлық 3 пән',
          ru: 'Все 3 предмета',
          en: 'All 3 subjects',
        ),
        Icons.emoji_events_rounded,
        c.content!.subjects.every(
          (s) => c.completedLessonsForSubject(s.id) > 0,
        ),
      ),
    ];

    String tr(String kk, String ru, String en) =>
        AppCopy.tr(lang, kk: kk, ru: ru, en: en);
    final guest = tr('Қонақ', 'Гость', 'Guest');
    final name = isSignedIn
        ? c.supabase.userDisplayName ?? tr('Қолданушы', 'Пользователь', 'User')
        : guest;
    final goal = c.dailyGoal;
    final today = c.answeredToday;
    final reached = today >= goal;
    final languages = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'};
    final goalTitle = tr('Күндік мақсат', 'Цель на день', 'Daily goal');
    final languageTitle = tr('Тіл', 'Язык', 'Language');
    final gradeTitle = tr('Сынып', 'Класс', 'Grade');
    final grade =
        c.supabase.currentUser?.userMetadata?['grade']?.toString() ?? '';
    final grades = {
      '': tr('Көрсетпеу', 'Не указывать', 'Not specified'),
      for (var i = 1; i <= 11; i++)
        '$i': tr('$i-сынып', '$i класс', 'Grade $i'),
    };
    final badges = achievements.where((a) => a.$3).length;
    final hints = [
      tr(
        'Алғашқы сабақты аяқта',
        'Заверши первый урок',
        'Complete your first lesson',
      ),
      tr(
        'Үш күн қатарынан оқы',
        'Занимайся три дня подряд',
        'Study three days in a row',
      ),
      tr(
        'Бір сабақтағы бес сұраққа дұрыс жауап бер',
        'Ответь верно на все пять вопросов урока',
        'Answer all five lesson questions correctly',
      ),
      tr(
        'Әр пәннен бір сабақ аяқта',
        'Заверши по уроку в каждом предмете',
        'Complete a lesson in each subject',
      ),
    ];
    void choose<T>(
      String title,
      Map<T, String> options,
      T selected,
      ValueChanged<T> onSelect,
    ) {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: qc.canvas,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 460),
        builder: (sheet) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            for (final entry in options.entries) ...[
              const SizedBox(height: 10),
              TactileButton(
                height: 56,
                backgroundColor: entry.key == selected
                    ? qc.accentSoft
                    : qc.surface,
                borderColor: entry.key == selected ? qc.accent : qc.border,
                lipColor: entry.key == selected
                    ? qc.accentLip
                    : qc.borderStrong,
                onPressed: () {
                  Navigator.pop(sheet);
                  onSelect(entry.key);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      entry.key == selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: entry.key == selected
                          ? qc.accent
                          : qc.borderStrong,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    void changeGoal() => choose(
      goalTitle,
      {
        for (final n in [5, 10, 15])
          n: tr('$n сұрақ', '$n вопросов', '$n questions'),
      },
      goal,
      c.setDailyGoal,
    );

    Widget panel(Widget child) => Container(
      decoration: BoxDecoration(
        color: qc.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: qc.border, width: 1.5),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    Widget row(
      IconData icon,
      Color color,
      Color soft,
      String label,
      VoidCallback tap, {
      Widget? trailing,
    }) => ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: color == qc.danger ? qc.danger : qc.ink,
        ),
      ),
      onTap: tap,
      trailing:
          trailing ?? Icon(Icons.chevron_right_rounded, color: qc.inkSubtle),
    );
    const divider = Divider(height: 1, indent: 62, endIndent: 14);
    const heading = TextStyle(fontSize: 19, fontWeight: FontWeight.w700);
    final dark = c.themeMode == ThemeMode.dark;
    return Column(
      children: [
        QadamTopBar(lang: lang, streak: c.streak, xp: c.xp, hearts: c.hearts),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: const Color(0xff147566),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 24,
                                  height: 1.1,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                isSignedIn
                                    ? tr(
                                        'Аккаунтқа кірдің',
                                        'Вход выполнен',
                                        'Signed in',
                                      )
                                    : tr(
                                        'Прогресс осы құрылғыда сақталады',
                                        'Прогресс сохраняется на этом устройстве',
                                        'Progress is saved on this device',
                                      ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        BarysMascot(
                          mood: reached
                              ? BarysMood.celebrating
                              : BarysMood.greeting,
                          size: 96,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final stat in [
                          (
                            tr('Сабақ', 'Уроки', 'Lessons'),
                            '$doneCount/${c.content!.lessons.length}',
                          ),
                          (
                            tr('Жетістік', 'Награды', 'Awards'),
                            '$badges/${achievements.length}',
                          ),
                          (
                            tr('Киіз үй', 'Юрта', 'Yurt'),
                            '${c.unlockedYurtParts}/4',
                          ),
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    stat.$2,
                                    style: monoStyle(
                                      size: 17,
                                      color: Colors.white,
                                    ),
                                  ),
                                  FittedBox(
                                    child: Text(
                                      stat.$1,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TactileButton(
                lipHeight: 0,
                height: 82,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                backgroundColor: qc.surface,
                lipColor: qc.borderStrong,
                borderColor: qc.border,
                onPressed: changeGoal,
                child: Row(
                  children: [
                    Icon(
                      reached
                          ? Icons.check_circle_rounded
                          : Icons.track_changes_rounded,
                      size: 34,
                      color: reached ? qc.accent : qc.history,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  goalTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '$today / $goal',
                                style: monoStyle(size: 13, color: qc.accentInk),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          TweenAnimationBuilder<double>(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 420),
                            tween: Tween(
                              begin: 0,
                              end: (today / goal).clamp(0.0, 1.0),
                            ),
                            builder: (_, v, child) => LinearProgressIndicator(
                              value: v,
                              color: qc.accent,
                              minHeight: 8,
                              backgroundColor: qc.surfaceSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.edit_rounded, color: qc.inkMuted, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                tr('Жетістіктер', 'Достижения', 'Achievements'),
                style: heading,
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, a) in achievements.indexed) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Expanded(
                      child: TactileButton(
                        lipHeight: 0,
                        height: 105,
                        radius: 15,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        backgroundColor: a.$3 ? qc.amberSoft : qc.surface,
                        borderColor: a.$3 ? qc.amber : qc.border,
                        lipColor: a.$3 ? qc.amberLip : qc.borderStrong,
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          showDragHandle: true,
                          useSafeArea: true,
                          backgroundColor: qc.canvas,
                          builder: (_) => SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 34),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(a.$2, size: 62, color: qc.amber),
                                Text(a.$1, style: heading),
                                const SizedBox(height: 8),
                                Text(hints[i], textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                Text(
                                  a.$3
                                      ? tr('Ашылды', 'Получено', 'Unlocked')
                                      : tr(
                                          'Әлі ашылмады',
                                          'Пока закрыто',
                                          'Locked',
                                        ),
                                  style: TextStyle(
                                    color: a.$3 ? qc.accentInk : qc.inkMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 21,
                                  backgroundColor: a.$3
                                      ? qc.amber
                                      : qc.surfaceSoft,
                                  child: Icon(
                                    a.$2,
                                    color: a.$3 ? Colors.white : qc.inkSubtle,
                                    size: 28,
                                  ),
                                ),
                                Positioned(
                                  right: -4,
                                  bottom: -2,
                                  child: Icon(
                                    a.$3
                                        ? Icons.check_circle_rounded
                                        : Icons.lock_rounded,
                                    size: 16,
                                    color: a.$3 ? qc.accent : qc.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            SizedBox(
                              height: 32,
                              child: Center(
                                child: Text(
                                  a.$1,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Text(tr('Баптаулар', 'Настройки', 'Settings'), style: heading),
              const SizedBox(height: 10),
              panel(
                Column(
                  children: [
                    row(
                      Icons.translate_rounded,
                      qc.math,
                      qc.mathSoft,
                      languageTitle,
                      () =>
                          choose(languageTitle, languages, lang, c.setLanguage),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            languages[lang] ?? lang,
                            style: TextStyle(color: qc.inkMuted),
                          ),
                          Icon(Icons.chevron_right_rounded, color: qc.inkMuted),
                        ],
                      ),
                    ),
                    divider,
                    if (isSignedIn) ...[
                      row(
                        Icons.school_outlined,
                        qc.math,
                        qc.mathSoft,
                        gradeTitle,
                        () => choose(gradeTitle, grades, grade, (next) async {
                          if (next == grade) return;
                          try {
                            await c.supabase.changeGrade(next);
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    tr(
                                      'Сынып сақталмады',
                                      'Не удалось сохранить класс',
                                      'Could not save grade',
                                    ),
                                  ),
                                ),
                              );
                            }
                          }
                        }),
                        trailing: Text(
                          grades[grade] ?? grades['']!,
                          style: TextStyle(color: qc.inkMuted),
                        ),
                      ),
                      divider,
                    ],
                    row(
                      Icons.dark_mode_rounded,
                      qc.reading,
                      qc.readingSoft,
                      tr('Қараңғы режим', 'Тёмная тема', 'Dark mode'),
                      () => c.setThemeMode(
                        dark ? ThemeMode.light : ThemeMode.dark,
                      ),
                      trailing: Switch(
                        activeTrackColor: qc.accent,
                        value: dark,
                        onChanged: (v) => c.setThemeMode(
                          v ? ThemeMode.dark : ThemeMode.light,
                        ),
                      ),
                    ),
                    divider,
                    row(
                      c.soundEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      qc.amber,
                      qc.amberSoft,
                      tr('Дыбыс', 'Звук', 'Sound'),
                      c.toggleSound,
                      trailing: Switch(
                        activeTrackColor: qc.accent,
                        value: c.soundEnabled,
                        onChanged: (_) => c.toggleSound(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(tr('Аккаунт', 'Аккаунт', 'Account'), style: heading),
              const SizedBox(height: 10),
              panel(
                Column(
                  children: [
                    if (isSignedIn)
                      row(
                        isSignedIn ? Icons.logout_rounded : Icons.login_rounded,
                        qc.accentInk,
                        qc.accentSoft,
                        isSignedIn
                            ? tr('Шығу', 'Выйти', 'Sign out')
                            : tr('Кіру', 'Войти', 'Sign in'),
                        () => c.supabase.signOut(),
                      ),
                    if (isSignedIn) divider,
                    row(
                      isSignedIn
                          ? Icons.delete_outline_rounded
                          : Icons.restart_alt_rounded,
                      qc.danger,
                      qc.dangerSoft,
                      isSignedIn
                          ? tr(
                              'Аккаунтты жою',
                              'Удалить аккаунт',
                              'Delete account',
                            )
                          : tr(
                              'Прогресті тазалау',
                              'Сбросить прогресс',
                              'Reset progress',
                            ),
                      () => _confirmResetOrDelete(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Builder(
                builder: (context) {
                  const url = String.fromEnvironment('GO_LENTA_URL');
                  final uri = Uri.tryParse(url);
                  final live =
                      uri != null &&
                      uri.scheme == 'https' &&
                      uri.host == 'apps.apple.com';
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        colors: [Color(0xff152940), Color(0xff443880)],
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xffa6ffe1),
                        child: Icon(
                          Icons.bolt_rounded,
                          color: Color(0xff152940),
                        ),
                      ),
                      title: const Text(
                        'Go Lenta',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        live
                            ? 'App Store'
                            : tr(
                                'Жақында App Store-да',
                                'Скоро в App Store',
                                'Coming to the App Store',
                              ),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Icon(
                        live ? Icons.north_east : Icons.apple,
                        color: Colors.white,
                      ),
                      onTap: live ? () => launchUrl(uri) : null,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
