import 'package:flutter/foundation.dart';
import '../../../core/services/analytics_service.dart';
import '../../auth/data/auth_exception.dart';
import '../../auth/data/auth_repository.dart';

/// Редагування профілю та зміна пароля.
class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier(this._repo);
  final AuthRepository _repo;

  bool _loading = false;
  String? _error;
  bool _needReauth = false; // потрібне повторне підтвердження пароля

  bool get loading => _loading;
  String? get error => _error;
  bool get needReauth => _needReauth;

  /// Скидання стану при відкритті діалогу (без сповіщення слухачів).
  void reset() {
    _error = null;
    _needReauth = false;
  }

  Future<bool> updateProfile({required String name, String? photoUrl}) =>
      _run(() => _repo.updateProfile(name: name, photoUrl: photoUrl), 'profile_updated');

  Future<bool> changePassword({required String newPassword, String? currentPassword}) => _run(() async {
        if (_needReauth && currentPassword != null) {
          await _repo.reauthenticate(currentPassword: currentPassword);
        }
        await _repo.changePassword(newPassword: newPassword);
      }, 'password_changed');

  Future<bool> _run(Future<void> Function() action, String analyticsEvent) async {
    if (_loading) return false;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      _needReauth = false;
      AnalyticsService.logEvent(analyticsEvent);
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      if (e.requiresRecentLogin) _needReauth = true;
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
