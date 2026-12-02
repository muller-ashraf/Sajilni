/// Application-wide constants and configuration values.
abstract final class AppConstants {
  static const String appName = 'سجلني | Sajilni';
  static const String appVersion = 'v1.0.0';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://nicjaaqvvhkrbeckyldl.supabase.co',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_q1FVXKdtd5Eol7og-8aaSQ_eItpXX2N',
  );
}
