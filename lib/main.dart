import 'screens/barys_screen.dart';
import 'widgets/barys_mascot.dart';
import 'package:flutter/material.dart';
import 'data/i18n.dart';
import 'screens/exam_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'services/supabase_service.dart';
import 'state/qadam_controller.dart';
import 'theme/qadam_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final supabase = SupabaseService();
  await supabase.initialize();
  final controller = QadamController(supabase: supabase);
  await controller.init();
  runApp(QadamApp(controller: controller));
}

class QadamApp extends StatelessWidget {
  const QadamApp({super.key, required this.controller});
  final QadamController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Qadam — ЕНТ / ҰБТ',
          theme: buildQadamTheme(Brightness.light),
          darkTheme: buildQadamTheme(Brightness.dark),
          themeMode: controller.themeMode,
          home: !controller.ready
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : !controller.onboardingDone
              ? _OnboardingHost(controller: controller)
              : _MainShell(controller: controller),
        );
      },
    );
  }
}

class _OnboardingHost extends StatelessWidget {
  const _OnboardingHost({required this.controller});
  final QadamController controller;

  @override
  Widget build(BuildContext context) {
    return OnboardingScreen(
      controller: controller,
      onStartGuestLesson: () {
        openLesson(
          context,
          controller,
          controller.content!.forSubject('history').first.lessons.first,
        );
      },
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.controller});
  final QadamController controller;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    final c = controller;
    final lang = c.lang;

    final pages = [
      HomeScreen(controller: c),
      ExamScreen(controller: c),
      ProgressScreen(controller: c),
      ProfileScreen(controller: c),
      if (c.tabIndex == 4)
        BarysScreen(
          controller: c,
          key: ValueKey((c.lang, c.supabase.currentUser?.id)),
        ),
    ];
    return Scaffold(
      backgroundColor: qc.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: TweenAnimationBuilder<double>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              tween: Tween(end: c.tabIndex.toDouble()),
              builder: (_, v, child) {
                final d = (v - c.tabIndex).clamp(-1.0, 1.0);
                return Transform.translate(
                  offset: Offset(-14 * d, 0),
                  child: Opacity(opacity: 1 - .24 * d.abs(), child: child),
                );
              },
              child: IndexedStack(
                index: c.tabIndex,
                children: [
                  for (int i = 0; i < pages.length; i++)
                    TickerMode(enabled: c.tabIndex == i, child: pages[i]),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: qc.surface,
          border: Border(top: BorderSide(color: qc.border, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    _BottomItem(
                      icon: Icons.alt_route_rounded,
                      label: AppCopy.tr(
                        lang,
                        kk: 'Жол',
                        ru: 'Путь',
                        en: 'Path',
                      ),
                      active: c.tabIndex == 0,
                      onTap: () => c.setTab(0),
                    ),
                    _BottomItem(
                      icon: Icons.assignment_rounded,
                      label: AppCopy.tr(
                        lang,
                        kk: 'Тест',
                        ru: 'Тест',
                        en: 'Test',
                      ),
                      active: c.tabIndex == 1,
                      onTap: () => c.setTab(1),
                    ),
                    _BottomItem(
                      icon: Icons.pets,
                      mascot: true,
                      label: 'AI',
                      active: c.tabIndex == 4,
                      onTap: () => c.setTab(4),
                    ),
                    _BottomItem(
                      icon: Icons.bar_chart_rounded,
                      label: AppCopy.tr(
                        lang,
                        kk: 'Прогресс',
                        ru: 'Прогресс',
                        en: 'Progress',
                      ),
                      active: c.tabIndex == 2,
                      onTap: () => c.setTab(2),
                    ),
                    _BottomItem(
                      icon: Icons.person_rounded,
                      label: AppCopy.tr(
                        lang,
                        kk: 'Профиль',
                        ru: 'Профиль',
                        en: 'Profile',
                      ),
                      active: c.tabIndex == 3,
                      onTap: () => c.setTab(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    this.mascot = false,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final bool mascot;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final qc = context.qc;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: mascot ? 1 : 7),
          decoration: BoxDecoration(
            color: active ? (qc.accentSoft) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mascot)
                const BarysMascot(
                  mood: BarysMood.greeting,
                  interactive: false,
                  size: 34,
                )
              else
                Icon(
                  icon,
                  size: 22,
                  color: active ? qc.accentInk : qc.inkMuted,
                ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: active ? qc.accentInk : qc.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
