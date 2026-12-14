import 'package:shared_preferences/shared_preferences.dart';

/// Локальне сховище налаштувань (key-value, SharedPreferences).
/// Зберігає налаштування сповіщень та обраний порядок сортування заходів.
class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferences _prefs;

  static const _kReminders = 'notify_event_reminders';
  static const _kTasks = 'notify_task_updates';
  static const _kNews = 'notify_newsletter';
  static const _kSort = 'events_sort';

  bool get eventReminders => _prefs.getBool(_kReminders) ?? true;
  bool get taskUpdates => _prefs.getBool(_kTasks) ?? true;
  bool get newsletter => _prefs.getBool(_kNews) ?? false;
  String? get eventsSort => _prefs.getString(_kSort);

  Future<void> setEventReminders(bool v) => _prefs.setBool(_kReminders, v);
  Future<void> setTaskUpdates(bool v) => _prefs.setBool(_kTasks, v);
  Future<void> setNewsletter(bool v) => _prefs.setBool(_kNews, v);
  Future<void> setEventsSort(String v) => _prefs.setString(_kSort, v);
}
