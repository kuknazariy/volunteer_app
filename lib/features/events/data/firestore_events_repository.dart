import 'package:cloud_firestore/cloud_firestore.dart';
import 'event.dart';
import 'events_repository.dart';

/// Колекція `events`: один документ = один захід.
class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository({FirebaseFirestore? db}) : _col = (db ?? FirebaseFirestore.instance).collection('events');

  final CollectionReference<Map<String, dynamic>> _col;

  Event _fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Event(
      id: d.id,
      title: m['title'] as String? ?? '',
      category: m['category'] as String? ?? kCategories.first,
      start: (m['start'] as Timestamp).toDate(),
      end: (m['end'] as Timestamp).toDate(),
      location: m['location'] as String? ?? '',
      description: m['description'] as String? ?? '',
      registered: (m['registered'] as num?)?.toInt() ?? 0,
      capacity: (m['capacity'] as num?)?.toInt() ?? 30,
      isDraft: m['isDraft'] as bool? ?? false,
      organizerId: m['organizerId'] as String? ?? '',
      coverUrl: m['coverUrl'] as String?,
    );
  }

  Map<String, dynamic> _toMap(Event e) => {
        'title': e.title,
        'category': e.category,
        'start': Timestamp.fromDate(e.start),
        'end': Timestamp.fromDate(e.end),
        'location': e.location,
        'description': e.description,
        'registered': e.registered,
        'capacity': e.capacity,
        'isDraft': e.isDraft,
        'organizerId': e.organizerId,
        'coverUrl': e.coverUrl,
      };

  @override
  Future<List<Event>> fetchEvents() async {
    final snap = await _col.orderBy('start').get();
    return snap.docs.map(_fromDoc).toList();
  }

  /// Синхронізація в реальному часі: список оновлюється без перезавантаження.
  Stream<List<Event>> watchEvents() => _col.orderBy('start').snapshots().map((s) => s.docs.map(_fromDoc).toList());

  @override
  Future<Event> create(Event event) async {
    final ref = await _col.add(_toMap(event)); // add() - id генерує Firestore
    return _fromDoc(await ref.get());
  }

  @override
  Future<Event> update(Event event) async {
    await _col.doc(event.id).update(_toMap(event));
    return event;
  }

  @override
  Future<void> delete(String id) => _col.doc(id).delete();
}
