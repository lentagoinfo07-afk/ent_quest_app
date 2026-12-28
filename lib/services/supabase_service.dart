import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Optional Supabase wrapper. Safe when SUPABASE_URL / SUPABASE_ANON_KEY are absent.
class SupabaseService {
  bool get isConfigured => AppConfig.isSupabaseConfigured;

  bool get isSignedIn =>
      isConfigured && Supabase.instance.client.auth.currentUser != null;

  User? get currentUser =>
      isConfigured ? Supabase.instance.client.auth.currentUser : null;

  bool get tutorAvailable => AppConfig.enableBarysAI && isSignedIn;

  Future<Map<String, dynamic>?> askBarys(Map<String, dynamic> request) async {
    if (!tutorAvailable) return null;
    final result = await Supabase.instance.client.functions
        .invoke('barys-ai', body: request)
        .timeout(const Duration(seconds: 60));
    return result.status == 200 && result.data is Map<String, dynamic>
        ? result.data as Map<String, dynamic>
        : null;
  }

  Future<void> syncMockLock(bool active) async {
    if (!tutorAvailable) return;
    await Supabase.instance.client
        .rpc(active ? 'barys_begin_mock' : 'barys_end_mock')
        .timeout(const Duration(seconds: 8));
  }

  String? get userDisplayName {
    final user = currentUser;
    if (user == null) return null;
    final meta = user.userMetadata;
    final name = meta?['full_name'] ?? meta?['name'];
    if (name is String && name.trim().isNotEmpty) return name.trim();
    return user.email;
  }

  Stream<AuthState>? get authChanges =>
      isConfigured ? Supabase.instance.client.auth.onAuthStateChange : null;

  Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

  Future<void> login(OAuthProvider provider) async {
    if (!isConfigured ||
        ![OAuthProvider.google, OAuthProvider.apple].contains(provider)) {
      throw StateError('OAuth unavailable');
    }
    final opened = await Supabase.instance.client.auth.signInWithOAuth(
      provider,
      redirectTo: kIsWeb
          ? Uri.base.queryParameters['admin'] == '1'
                ? '${Uri.base.origin}/?admin=1'
                : Uri.base.origin
          : 'kz.qadam.app://login-callback/',
    );
    if (!opened) throw StateError('OAuth unavailable');
  }

  Future<void> signOut() async {
    if (!isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }

  Future<void> deleteAccount() async {
    if (!isConfigured || !isSignedIn) return;
    await Supabase.instance.client.rpc('delete_my_account');
    await Supabase.instance.client.auth.signOut();
  }

  Future<void> changeGrade(String grade) async {
    await Supabase.instance.client.auth.updateUser(
      UserAttributes(data: {'grade': grade}),
    );
  }

  Future<Map<String, dynamic>?> pullProgress() async {
    final user = currentUser;
    if (!isConfigured || user == null) return null;
    final res = await Supabase.instance.client
        .from('user_progress')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();
    return res;
  }

  Future<void> pushProgress(Map<String, dynamic> payload) async {
    final user = currentUser;
    if (!isConfigured || user == null) return;
    await Supabase.instance.client.from('user_progress').upsert({
      'user_id': user.id,
      ...payload,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
