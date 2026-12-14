import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_app/core/config/app_config.dart';

/// Перевіряє, що конфігурація підхопилася з --dart-define-from-file.
/// У CI тести запускаються з .env.prod, тому очікується production.
void main() {
  test('configuration is read from dart-define', () {
    const expectedEnv = String.fromEnvironment('APP_ENV', defaultValue: 'production');
    expect(AppConfig.appEnv, expectedEnv);
    expect(AppConfig.isDev, expectedEnv == 'development');
    expect(AppConfig.enableLogging, AppConfig.isDev);
    expect(AppConfig.storage, 'supabase');
  });
}
