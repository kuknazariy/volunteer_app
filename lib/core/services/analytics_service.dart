import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Обгортка над Firebase Analytics: помилка аналітики не ламає інтерфейс.
class AnalyticsService {
  static FirebaseAnalytics get _a => FirebaseAnalytics.instance;

  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Analytics error: $e');
    }
  }

  static Future<void> logSignUp() => _safe(() => _a.logSignUp(signUpMethod: 'email'));
  static Future<void> logLogin() => _safe(() => _a.logLogin(loginMethod: 'email'));
  static Future<void> logScreen(String name) => _safe(() => _a.logScreenView(screenName: name));
  static Future<void> logEvent(String name, {Map<String, Object>? parameters}) =>
      _safe(() => _a.logEvent(name: name, parameters: parameters));
}
