import 'package:flutter/foundation.dart';
import '../../../core/storage/settings_store.dart';

/// Налаштування сповіщень: читаються з SharedPreferences і зберігаються між запусками.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._store)
      : _reminders = _store.eventReminders,
        _tasks = _store.taskUpdates,
        _news = _store.newsletter;

  final SettingsStore _store;
  bool _reminders;
  bool _tasks;
  bool _news;

  bool get eventReminders => _reminders;
  bool get taskUpdates => _tasks;
  bool get newsletter => _news;

  Future<void> setEventReminders(bool v) async {
    _reminders = v;
    notifyListeners();
    await _store.setEventReminders(v);
  }

  Future<void> setTaskUpdates(bool v) async {
    _tasks = v;
    notifyListeners();
    await _store.setTaskUpdates(v);
  }

  Future<void> setNewsletter(bool v) async {
    _news = v;
    notifyListeners();
    await _store.setNewsletter(v);
  }
}
