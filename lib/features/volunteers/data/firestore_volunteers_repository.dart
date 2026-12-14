import 'package:cloud_firestore/cloud_firestore.dart';
import 'volunteer.dart';
import 'volunteers_repository.dart';

/// Підколекція `events/{eventId}/volunteers`.
/// Для екрана Volunteers (усі заходи) використовується collectionGroup-запит.
class FirestoreVolunteersRepository implements VolunteersRepository {
  FirestoreVolunteersRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _sub(String eventId) =>
      _db.collection('events').doc(eventId).collection('volunteers');

  Volunteer _fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Volunteer(
      id: d.id,
      eventId: m['eventId'] as String? ?? d.reference.parent.parent!.id,
      name: m['name'] as String? ?? '',
      email: m['email'] as String? ?? '',
      role: m['role'] as String? ?? 'Volunteer',
      status: m['status'] as String? ?? 'Confirmed',
    );
  }

  Map<String, dynamic> _toMap(Volunteer v) =>
      {'eventId': v.eventId, 'name': v.name, 'email': v.email, 'role': v.role, 'status': v.status};

  @override
  Future<List<Volunteer>> fetchVolunteers() async =>
      (await _db.collectionGroup('volunteers').get()).docs.map(_fromDoc).toList();

  @override
  Future<Volunteer> create(Volunteer v) async {
    final ref = await _sub(v.eventId).add(_toMap(v));
    return _fromDoc(await ref.get());
  }

  @override
  Future<Volunteer> update(Volunteer v) async {
    await _sub(v.eventId).doc(v.id).update(_toMap(v));
    return v;
  }

  @override
  Future<void> delete(Volunteer v) => _sub(v.eventId).doc(v.id).delete();
}
