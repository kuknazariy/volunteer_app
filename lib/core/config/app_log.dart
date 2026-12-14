import 'app_config.dart';

/// Логування, яке вмикається параметром ENABLE_LOGGING (увімкнене лише в dev).
/// Використано print, бо debugPrint у release-збірці для вебу не виводить у консоль.
class AppLog {
  static void d(String message) {
    // ignore: avoid_print
    if (AppConfig.enableLogging) print('[${AppConfig.appEnv}] $message');
  }
}
