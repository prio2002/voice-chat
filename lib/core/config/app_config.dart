/// Centralized, compile-time environment configuration for Fun Star.
///
/// Values are passed via `--dart-define` or `--dart-define-from-file=.env`.
/// Never store backend secrets (such as Supabase service role keys or Agora
/// app certificates) in client code.
abstract final class AppConfig {
  static const String appName = 'Fun Star';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String agoraAppId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: '',
  );

  /// Returns true when both Supabase URL and anon key have been supplied.
  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseUrl.contains('YOUR_PROJECT_REF') &&
      !supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY');

  /// Returns true when an Agora App ID has been supplied.
  static bool get isAgoraConfigured =>
      agoraAppId.isNotEmpty && !agoraAppId.contains('YOUR_AGORA_APP_ID');
}
