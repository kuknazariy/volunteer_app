import 'package:sentry_flutter/sentry_flutter.dart';

/// Crashlytics не підтримує Web, тому звіти про помилки надсилаються в Sentry.
class ErrorReporter {
  static Future<void> report(Object error, StackTrace stackTrace) async {
    await Sentry.captureException(error, stackTrace: stackTrace);
  }

  /// Тестова помилка для перевірки інтеграції.
  static Future<void> sendTestError() async {
    try {
      throw StateError('Test error: manual Sentry check (profile screen)');
    } catch (e, st) {
      await report(e, st);
    }
  }
}
