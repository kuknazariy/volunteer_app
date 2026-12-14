import '../../../core/config/app_log.dart';
import 'package:flutter/foundation.dart';
import '../../../core/storage/settings_store.dart';
import '../data/event.dart';
import '../data/events_repository.dart';

enum EventSort { dateAsc, dateDesc, title, availability }

/// Стан списку заходів: завантаження, фільтри, сортування, CRUD.
class EventsProvider extends ChangeNotifier {
  EventsProvider(this._repo, {SettingsStore? store}) : _store = store;

  final EventsRepository _repo;
  final SettingsStore? _store;

  List<Event> _events = [];
  bool _loading = false;
  bool _saving = false;
  bool _loaded = false;
  String? _error;
  String _category = 'All events';
  String _query = '';
  EventSort _sort = EventSort.dateAsc;

  List<Event> get all => List.unmodifiable(_events);
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  String get category => _category;
  String get query => _query;
  EventSort get sort => _sort;

  Event? byId(String id) {
    for (final e in _events) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Опубліковані заходи за датою.
  List<Event> get upcoming => _events.where((e) => !e.isDraft).toList()..sort((a, b) => a.start.compareTo(b.start));

  Event? get next => upcoming.isEmpty ? null : upcoming.first;

  /// Відфільтрований і відсортований список для екрана Events.
  List<Event> get visible {
    final q = _query.trim().toLowerCase();
    final list = _events
        .where((e) =>
            (_category == 'All events' || e.category == _category) &&
            (q.isEmpty || '${e.title} ${e.location} ${e.category}'.toLowerCase().contains(q)))
        .toList();
    switch (_sort) {
      case EventSort.dateAsc:
        list.sort((a, b) => a.start.compareTo(b.start));
      case EventSort.dateDesc:
        list.sort((a, b) => b.start.compareTo(a.start));
      case EventSort.title:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case EventSort.availability:
        list.sort((a, b) => b.spotsLeft.compareTo(a.spotsLeft));
    }
    return list;
  }

  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final saved = _store?.eventsSort;
      if (saved != null) {
        _sort = EventSort.values.firstWhere((s) => s.name == saved, orElse: () => EventSort.dateAsc);
      }
      _events = await _repo.fetchEvents();
      AppLog.d('EventsProvider: loaded ${_events.length} events');
      _loaded = true;
    } catch (e) {
      AppLog.d('EventsProvider: load failed: $e');
      _error = 'Could not load events. Please try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setCategory(String v) {
    _category = v;
    notifyListeners();
  }

  void setQuery(String v) {
    _query = v;
    notifyListeners();
  }

  void setSort(EventSort v) {
    _sort = v;
    _store?.setEventsSort(v.name); // збереження вибору між запусками
    notifyListeners();
  }

  /// Створює (id порожній) або оновлює захід.
  Future<bool> save(Event event) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      if (event.id.isEmpty) {
        final created = await _repo.create(event);
        _events = [..._events, created];
      } else {
        final updated = await _repo.update(event);
        _events = [for (final e in _events) e.id == updated.id ? updated : e];
      }
      return true;
    } catch (_) {
      _error = 'Could not save the event.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> remove(String id) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.delete(id);
      _events = _events.where((e) => e.id != id).toList();
      return true;
    } catch (_) {
      _error = 'Could not delete the event.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
