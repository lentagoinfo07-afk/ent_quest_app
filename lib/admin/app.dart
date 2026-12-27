import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/publications.dart';
import '../services/supabase_service.dart';
import '../theme/qadam_theme.dart';
import 'studio.dart';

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
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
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
          messenger.currentState?.showSnackBar(
            const SnackBar(
              content: Text('Не удалось изменить сеанс. Проверьте соединение.'),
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
          scaffoldBackgroundColor: const Color(0xfff3f6f5),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xff086951),
              foregroundColor: Colors.white,
              minimumSize: const Size(40, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Color(0xffdbe5df)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Color(0xff086951), width: 1.5),
            ),
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),
        home: demo || user != null
            ? Studio(signOut: demo ? null : () => authenticate())
            : Scaffold(
                body: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset(
                            'assets/mascot/barys_greeting.png',
                            height: 104,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Qadam Studio',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            service.isConfigured
                                ? 'Войдите с аккаунтом редактора'
                                : 'Вход для редакторов не настроен. Подключите Supabase или запустите демо.',
                            textAlign: TextAlign.center,
                          ),
                          if (service.isConfigured)
                            for (final provider in [
                              OAuthProvider.google,
                              OAuthProvider.apple,
                            ])
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: FilledButton(
                                  onPressed: () => authenticate(provider),
                                  child: Text(
                                    provider == OAuthProvider.google
                                        ? 'Войти через Google'
                                        : 'Войти через Apple ID',
                                  ),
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
  );
}
