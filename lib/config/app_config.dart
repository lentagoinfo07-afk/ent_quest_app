/// Build-time configuration injected via `--dart-define`.
/// Never hardcode real credentials in source files.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const enableBarysAI = bool.fromEnvironment('BARYS_AI_ENABLED');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
