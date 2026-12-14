import 'task.dart';

abstract class TasksRepository {
  Future<List<Task>> fetchTasks();
  Future<Task> create(Task task);
  Future<Task> update(Task task);
  Future<void> delete(String id);
}

class InMemoryTasksRepository implements TasksRepository {
  final List<Task> _items = [
    Task(id: 't1', eventId: 'e1', category: 'Volunteer care', title: 'Set up refreshment station', description: 'Prepare water, coffee, and snacks near the meeting point.', due: DateTime(2026, 10, 24, 8, 45), assignees: ['Sam Wilson', 'Sofia Ramirez'], comments: 2),
    Task(id: 't2', eventId: 'e1', category: 'Documentation', title: 'Photograph our impact', description: 'Capture before-and-after photos of each cleanup zone.', due: DateTime(2026, 10, 24, 9), assignees: ['Jordan Ellis'], comments: 1),
    Task(id: 't3', eventId: 'e1', category: 'Impact tracking', title: 'Weigh & log collected litter', description: 'Record bag weights and recycling totals for our impact report.', due: DateTime(2026, 10, 24, 11, 30), assignees: ['Alex Morgan', 'Sam Wilson']),
    Task(id: 't4', eventId: 'e1', category: 'Coordination', title: 'Set up volunteer check-in', description: 'Welcome volunteers, confirm attendance, and hand out name tags.', due: DateTime(2026, 10, 24, 8, 30), assignees: ['Priya Shah', 'Maya Chen'], comments: 4, status: TaskStatus.inProgress, urgent: true),
    Task(id: 't5', eventId: 'e1', category: 'Logistics', title: 'Distribute cleanup supplies', description: 'Place gloves, grabbers, and sorting bags at each zone.', due: DateTime(2026, 10, 24, 8, 45), assignees: ['Jordan Ellis', 'Alex Morgan'], comments: 2, status: TaskStatus.inProgress),
    Task(id: 't6', eventId: 'e1', category: 'Coordination', title: 'Brief zone leaders', description: 'Review safety, routes, and recycling guidelines with team leads.', due: DateTime(2026, 10, 24, 8, 50), assignees: ['Maya Chen', 'Jordan Ellis'], comments: 1, status: TaskStatus.inProgress),
    Task(id: 't7', eventId: 'e1', category: 'Logistics', title: 'Confirm equipment pickup', description: 'Collect cleanup kits from the Portland Parks supply team.', due: DateTime(2026, 10, 23, 16), assignees: ['Sam Wilson'], comments: 3, status: TaskStatus.completed),
    Task(id: 't8', eventId: 'e1', category: 'Communication', title: 'Send volunteer reminders', description: 'Share the meeting point, packing list, and weather update.', due: DateTime(2026, 10, 23, 18), assignees: ['Maya Chen'], comments: 2, status: TaskStatus.completed),
  ];

  Future<void> _lag() => Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<List<Task>> fetchTasks() async {
    await _lag();
    return List.of(_items);
  }

  @override
  Future<Task> create(Task t) async {
    await _lag();
    final created = Task(
      id: 't${DateTime.now().microsecondsSinceEpoch}',
      eventId: t.eventId, category: t.category, title: t.title, description: t.description,
      due: t.due, assignees: t.assignees, comments: t.comments, status: t.status, urgent: t.urgent,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Task> update(Task t) async {
    await _lag();
    final i = _items.indexWhere((x) => x.id == t.id);
    if (i < 0) throw StateError('Task not found');
    _items[i] = t;
    return t;
  }

  @override
  Future<void> delete(String id) async {
    await _lag();
    _items.removeWhere((t) => t.id == id);
  }
}
