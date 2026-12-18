/// Build-time settings, passed with `--dart-define-from-file=env.json`.
///
/// `env.json` is git-ignored. Copy `env.example.json` to create it.
/// Only public values belong here: the Supabase URL, the publishable key and
/// the Google "Web client ID". Never the secret key or any password.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  static bool get isGoogleConfigured =>
      googleWebClientId.isNotEmpty && !googleWebClientId.startsWith('xxxx');
}
