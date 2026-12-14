import 'package:flutter/foundation.dart';

import 'app_config.dart';

/// Логування, яке вмикається параметром ENABLE_LOGGING (увімкнене лише в dev).
class AppLog {
  static void d(String message) {
    if (AppConfig.enableLogging) debugPrint('[${AppConfig.appEnv}] $message');
  }
}
