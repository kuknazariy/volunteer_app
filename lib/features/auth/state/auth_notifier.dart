import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/error_reporter.dart';
import '../data/app_user.dart';
import '../data/auth_exception.dart';
import '../data/auth_repository.dart';

/// Стан автентифікації: поточний користувач, завантаження, помилка.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repo) {
    _user = _repo.currentUser;
    _sub = _repo.userChanges.listen((u) {
      _user = u;
      _initialized = true;
      notifyListeners();
    });
  }

  final AuthRepository _repo;
  late final StreamSubscription<AppUser?> _sub;

  AppUser? _user;
  bool _initialized = false; // true після першої відповіді Firebase (відновлення сеансу)
  bool _loading = false;
  String? _error;

  AppUser? get user => _user;
  bool get initialized => _initialized;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> signIn({required String email, required String password}) => _run(() async {
        await _repo.signIn(email: email, password: password);
        AnalyticsService.logLogin();
      });

  Future<bool> signUp({required String name, required String email, required String password}) => _run(() async {
        await _repo.signUp(name: name, email: email, password: password);
        AnalyticsService.logSignUp();
      });

  Future<bool> resetPassword(String email) => _run(() async {
        try {
          await _repo.sendPasswordReset(email);
        } on AuthException catch (e) {
          if (e.code != 'user-not-found') rethrow; // не розкриваємо наявність акаунта
        }
        AnalyticsService.logEvent('password_reset_requested');
      });

  Future<void> signOut() async {
    AnalyticsService.logEvent('logout');
    await _repo.signOut();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_loading) return false; // блокування повторного надсилання
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (e, st) {
      ErrorReporter.report(e, st);
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
