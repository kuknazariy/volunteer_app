/// Конфігурація застосунку. Значення передаються під час запуску чи збирання:
///   flutter run -d chrome --dart-define-from-file=.env.dev
///   flutter build web --dart-define-from-file=.env.prod
/// Без параметрів застосунок працює як prod (значення за замовчуванням).
class AppConfig {
  /// Середовище: 'development' або 'production'.
  static const String appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'production');

  /// Назва застосунку (вкладка браузера, бічна панель).
  static const String appName = String.fromEnvironment('APP_NAME', defaultValue: 'Volunteer Event Organizer');

  /// Розширене логування в консоль.
  static const bool enableLogging = bool.fromEnvironment('ENABLE_LOGGING');

  static bool get isDev => appEnv == 'development';

  /// DSN Sentry передається під час запуску, щоб не зберігати його в коді.
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  /// Сховище файлів: 'firebase' (за замовчуванням) або 'supabase'.
  static const String storage = String.fromEnvironment('STORAGE', defaultValue: 'firebase');
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Публічний anon-ключ Supabase: не зберігається в репозиторії, передається
  /// окремо (--dart-define=SUPABASE_KEY=... локально або з GitHub Secrets у CI).
  static const String supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  static const String supabaseBucket = String.fromEnvironment('SUPABASE_BUCKET', defaultValue: 'media');
}
