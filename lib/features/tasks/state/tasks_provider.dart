import 'package:flutter/foundation.dart';
import '../data/task.dart';
import '../data/tasks_repository.dart';

class TasksProvider extends ChangeNotifier {
  TasksProvider(this._repo);
  final TasksRepository _repo;

  List<Task> _tasks = [];
  bool _loading = false;
  bool _saving = false;
  bool _loaded = false;
  String? _error;
  TaskStatus? _filter; // null = усі статуси (екран My tasks)

  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  TaskStatus? get filter => _filter;
  List<Task> get all => List.unmodifiable(_tasks);
  int get openCount => _tasks.where((t) => t.status != TaskStatus.completed).length;

  List<Task> forEvent(String eventId) => _tasks.where((t) => t.eventId == eventId).toList();

  List<Task> byStatus(String eventId, TaskStatus s) =>
      _tasks.where((t) => t.eventId == eventId && t.status == s).toList()..sort((a, b) => a.due.compareTo(b.due));

  /// Готовність заходу: частка виконаних завдань.
  double progress(String eventId) {
    final list = forEvent(eventId);
    if (list.isEmpty) return 0;
    return list.where((t) => t.status == TaskStatus.completed).length / list.length;
  }

  /// Відфільтрований і відсортований за терміном список для екрана My tasks.
  List<Task> get visible =>
      _tasks.where((t) => _filter == null || t.status == _filter).toList()..sort((a, b) => a.due.compareTo(b.due));

  void setFilter(TaskStatus? s) {
    _filter = s;
    notifyListeners();
  }

  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _tasks = await _repo.fetchTasks();
      _loaded = true;
    } catch (_) {
      _error = 'Could not load tasks. Please try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> save(Task task) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      if (task.id.isEmpty) {
        final created = await _repo.create(task);
        _tasks = [..._tasks, created];
      } else {
        final updated = await _repo.update(task);
        _tasks = [for (final t in _tasks) t.id == updated.id ? updated : t];
      }
      return true;
    } catch (_) {
      _error = 'Could not save the task.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Зміна статусу (перетягування на дошці): оновлюємо одразу, при помилці відкочуємо.
  Future<void> move(Task task, TaskStatus status) async {
    if (task.status == status) return;
    final before = _tasks;
    _tasks = [for (final t in _tasks) t.id == task.id ? t.copyWith(status: status) : t];
    notifyListeners();
    try {
      await _repo.update(task.copyWith(status: status));
    } catch (_) {
      _tasks = before;
      _error = 'Could not move the task.';
      notifyListeners();
    }
  }

  Future<bool> remove(String id) async {
    try {
      await _repo.delete(id);
      _tasks = _tasks.where((t) => t.id != id).toList();
      notifyListeners();
      return true;
    } catch (_) {
      _error = 'Could not delete the task.';
      notifyListeners();
      return false;
    }
  }
}
