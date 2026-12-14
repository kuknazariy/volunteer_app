enum TaskStatus { todo, inProgress, completed }

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
        TaskStatus.todo => 'To do',
        TaskStatus.inProgress => 'In progress',
        TaskStatus.completed => 'Completed',
      };
}

const kTaskCategories = ['Volunteer care', 'Documentation', 'Impact tracking', 'Coordination', 'Logistics', 'Communication'];

class Task {
  final String id; // порожній id означає нове завдання
  final String eventId;
  final String category;
  final String title;
  final String description;
  final DateTime due;
  final List<String> assignees;
  final int comments;
  final TaskStatus status;
  final bool urgent;

  const Task({
    required this.id,
    required this.eventId,
    required this.category,
    required this.title,
    this.description = '',
    required this.due,
    this.assignees = const [],
    this.comments = 0,
    this.status = TaskStatus.todo,
    this.urgent = false,
  });

  Task copyWith({
    String? category,
    String? title,
    String? description,
    DateTime? due,
    List<String>? assignees,
    TaskStatus? status,
  }) =>
      Task(
        id: id,
        eventId: eventId,
        category: category ?? this.category,
        title: title ?? this.title,
        description: description ?? this.description,
        due: due ?? this.due,
        assignees: assignees ?? this.assignees,
        comments: comments,
        status: status ?? this.status,
        urgent: urgent,
      );
}
