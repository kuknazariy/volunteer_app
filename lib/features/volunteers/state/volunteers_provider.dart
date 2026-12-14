import 'package:flutter/foundation.dart';
import '../data/volunteer.dart';
import '../data/volunteers_repository.dart';

class VolunteersProvider extends ChangeNotifier {
  VolunteersProvider(this._repo);
  final VolunteersRepository _repo;

  List<Volunteer> _items = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  String _query = '';
  String _role = 'All roles';

  bool get loading => _loading;
  String? get error => _error;
  String get query => _query;
  String get role => _role;
  List<Volunteer> get all => List.unmodifiable(_items);

  Volunteer? byId(String id) {
    for (final v in _items) {
      if (v.id == id) return v;
    }
    return null;
  }

  List<Volunteer> forEvent(String eventId) => _items.where((v) => v.eventId == eventId).toList();

  /// Відфільтрований за ім'ям/email і роллю список для екрана Volunteers.
  List<Volunteer> get visible {
    final q = _query.trim().toLowerCase();
    return _items
        .where((v) =>
            (_role == 'All roles' || v.role == _role) &&
            (q.isEmpty || '${v.name} ${v.email}'.toLowerCase().contains(q)))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  void setQuery(String v) {
    _query = v;
    notifyListeners();
  }

  void setRole(String v) {
    _role = v;
    notifyListeners();
  }

  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.fetchVolunteers();
      _loaded = true;
    } catch (_) {
      _error = 'Could not load volunteers. Please try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> invite(Volunteer v) => _mutate(() async {
        final created = await _repo.create(v);
        _items = [..._items, created];
      }, 'Could not invite the volunteer.');

  Future<bool> update(Volunteer v) => _mutate(() async {
        final updated = await _repo.update(v);
        _items = [for (final x in _items) x.id == updated.id ? updated : x];
      }, 'Could not update the volunteer.');

  Future<bool> remove(String id) {
    final target = byId(id);
    if (target == null) return Future.value(false);
    return _mutate(() async {
      await _repo.delete(target);
      _items = _items.where((v) => v.id != id).toList();
    }, 'Could not remove the volunteer.');
  }

  Future<bool> _mutate(Future<void> Function() action, String errorText) async {
    _error = null;
    try {
      await action();
      return true;
    } catch (_) {
      _error = errorText;
      return false;
    } finally {
      notifyListeners();
    }
  }
}
