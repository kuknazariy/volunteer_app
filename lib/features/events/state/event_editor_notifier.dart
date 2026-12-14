import 'package:flutter/foundation.dart';
import '../data/event.dart';
import 'events_provider.dart';

enum EditorStatus { idle, saving, created, updated, failure }

/// Менеджер стану форми створення/редагування заходу.
/// Подає UI стани: idle -> saving -> created | updated | failure.
/// Список заходів оновлює EventsProvider (єдине джерело даних).
class EventEditorNotifier extends ChangeNotifier {
  EventEditorNotifier(this._events);
  final EventsProvider _events;

  EditorStatus _status = EditorStatus.idle;
  String? _error;

  EditorStatus get status => _status;
  bool get saving => _status == EditorStatus.saving;
  String? get error => _error;

  Future<bool> submit(Event event) async {
    if (saving) return false;
    final isNew = event.id.isEmpty;
    _status = EditorStatus.saving;
    _error = null;
    notifyListeners();
    final ok = await _events.save(event);
    _status = ok ? (isNew ? EditorStatus.created : EditorStatus.updated) : EditorStatus.failure;
    _error = ok ? null : _events.error;
    notifyListeners();
    return ok;
  }

  Future<bool> delete(String id) async {
    if (saving) return false;
    _status = EditorStatus.saving;
    notifyListeners();
    final ok = await _events.remove(id);
    _status = ok ? EditorStatus.idle : EditorStatus.failure;
    _error = ok ? null : _events.error;
    notifyListeners();
    return ok;
  }
}
