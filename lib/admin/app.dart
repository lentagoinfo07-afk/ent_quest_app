import 'studio_language.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/publications.dart';
import '../services/supabase_service.dart';
import '../theme/qadam_theme.dart';
import 'studio.dart';
import 'sign_in.dart';
import 'studio_shell.dart';

class AdminApp extends StatefulWidget {
  const AdminApp({super.key, required this.service});
  final SupabaseService service;
  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  SupabaseService get service => widget.service;

  @override
  Widget build(BuildContext context) => StudioLanguage(
    child: StreamBuilder<AuthState>(
      stream: service.authChanges,
      builder: (context, snapshot) {
        final user = service.currentUser;
        final demo = !service.isConfigured && Publications.demo;

        Future<void> authenticate([OAuthProvider? provider]) async {
          try {
            if (provider == null) {
              await service.signOut();
            } else {
              await service.login(provider);
            }
          } catch (_) {
            if (!context.mounted) return;
            messenger.currentState?.showSnackBar(
              SnackBar(
                content: Text(
                  context.tr(
                    'Не удалось изменить сеанс. Проверьте соединение.',
                    'Сеансты өзгерту мүмкін болмады. Байланысты тексеріңіз.',
                  ),
                ),
              ),
            );
          }
        }

        return MaterialApp(
          key: ValueKey(user?.id),
          scaffoldMessengerKey: messenger,
          title: 'Qadam Studio',
          debugShowCheckedModeBanner: false,
          theme: buildQadamTheme(Brightness.light).copyWith(
            scaffoldBackgroundColor: baseColor,
            colorScheme: const ColorScheme.light(
              primary: pine,
              onPrimary: baseColor,
              surface: panel,
              onSurface: ink,
              onSurfaceVariant: muted,
              outline: line,
              secondary: pine,
            ),
            dividerColor: line,
            canvasColor: panel,
            navigationBarTheme: const NavigationBarThemeData(
              labelTextStyle: WidgetStatePropertyAll(
                TextStyle(fontSize: 11, color: ink),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: ink,
                side: const BorderSide(color: line),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: pine),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: pine,
                foregroundColor: baseColor,
                minimumSize: const Size(40, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide(color: line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide(color: pine, width: 1.5),
              ),
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
          ),
          home: demo || user != null
              ? Studio(signOut: demo ? null : () => authenticate())
              : StudioSignIn(
                  google: service.isConfigured
                      ? () => authenticate(OAuthProvider.google)
                      : null,
                  apple: !service.isConfigured
                      ? null
                      : () => const bool.fromEnvironment('QADAM_APPLE_ENABLED')
                            ? authenticate(OAuthProvider.apple)
                            : messenger.currentState?.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr(
                                      'Вход через Apple ID пока недоступен. Используйте Google.',
                                      'Apple ID арқылы кіру әзірге қолжетімсіз. Google арқылы кіріңіз.',
                                    ),
                                  ),
                                ),
                              ),
                ),
        );
      },
    ),
  );
}
