import 'package:cloud_firestore/cloud_firestore.dart';
import 'task.dart';
import 'tasks_repository.dart';

/// Колекція `tasks`: документ містить eventId (зв'язок із заходом).
class FirestoreTasksRepository implements TasksRepository {
  FirestoreTasksRepository({FirebaseFirestore? db}) : _col = (db ?? FirebaseFirestore.instance).collection('tasks');

  final CollectionReference<Map<String, dynamic>> _col;

  Task _fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Task(
      id: d.id,
      eventId: m['eventId'] as String? ?? '',
      category: m['category'] as String? ?? kTaskCategories.first,
      title: m['title'] as String? ?? '',
      description: m['description'] as String? ?? '',
      due: (m['due'] as Timestamp).toDate(),
      assignees: List<String>.from(m['assignees'] as List? ?? const []),
      comments: (m['comments'] as num?)?.toInt() ?? 0,
      status: TaskStatus.values.firstWhere((s) => s.name == m['status'], orElse: () => TaskStatus.todo),
      urgent: m['urgent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _toMap(Task t) => {
        'eventId': t.eventId,
        'category': t.category,
        'title': t.title,
        'description': t.description,
        'due': Timestamp.fromDate(t.due),
        'assignees': t.assignees,
        'comments': t.comments,
        'status': t.status.name,
        'urgent': t.urgent,
      };

  @override
  Future<List<Task>> fetchTasks() async => (await _col.get()).docs.map(_fromDoc).toList();

  Stream<List<Task>> watchTasks() => _col.snapshots().map((s) => s.docs.map(_fromDoc).toList());

  @override
  Future<Task> create(Task task) async {
    final ref = await _col.add(_toMap(task));
    return _fromDoc(await ref.get());
  }

  @override
  Future<Task> update(Task task) async {
    await _col.doc(task.id).update(_toMap(task));
    return task;
  }

  @override
  Future<void> delete(String id) => _col.doc(id).delete();
}
