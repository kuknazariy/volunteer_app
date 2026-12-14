import 'volunteer.dart';

abstract class VolunteersRepository {
  Future<List<Volunteer>> fetchVolunteers();
  Future<Volunteer> create(Volunteer v);
  Future<Volunteer> update(Volunteer v);
  Future<void> delete(Volunteer v);
}

class InMemoryVolunteersRepository implements VolunteersRepository {
  final List<Volunteer> _items = [
    const Volunteer(id: 'v1', eventId: 'e1', name: 'Maya Chen', email: 'maya.chen@gmail.com', role: 'Event organizer'),
    const Volunteer(id: 'v2', eventId: 'e1', name: 'Jordan Ellis', email: 'jordan.ellis@gmail.com', role: 'Team lead', status: 'Attended'),
    const Volunteer(id: 'v3', eventId: 'e1', name: 'Sofia Ramirez', email: 'sofia.ramirez@gmail.com'),
    const Volunteer(id: 'v4', eventId: 'e1', name: 'Alex Morgan', email: 'alex.morgan@gmail.com'),
    const Volunteer(id: 'v5', eventId: 'e1', name: 'Priya Shah', email: 'priya.shah@gmail.com', role: 'Check-in lead', status: 'Attended'),
    const Volunteer(id: 'v6', eventId: 'e1', name: 'Sam Wilson', email: 'sam.wilson@gmail.com'),
    const Volunteer(id: 'v7', eventId: 'e2', name: 'Liam Carter', email: 'liam.carter@gmail.com', role: 'Team lead'),
    const Volunteer(id: 'v8', eventId: 'e2', name: 'Emma Novak', email: 'emma.novak@gmail.com'),
    const Volunteer(id: 'v9', eventId: 'e3', name: 'Noah Kim', email: 'noah.kim@gmail.com'),
  ];

  Future<void> _lag() => Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<List<Volunteer>> fetchVolunteers() async {
    await _lag();
    return List.of(_items);
  }

  @override
  Future<Volunteer> create(Volunteer v) async {
    await _lag();
    final created = Volunteer(
      id: 'v${DateTime.now().microsecondsSinceEpoch}',
      eventId: v.eventId, name: v.name, email: v.email, role: v.role, status: v.status,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Volunteer> update(Volunteer v) async {
    await _lag();
    final i = _items.indexWhere((x) => x.id == v.id);
    if (i < 0) throw StateError('Volunteer not found');
    _items[i] = v;
    return v;
  }

  @override
  Future<void> delete(Volunteer v) async {
    await _lag();
    _items.removeWhere((x) => x.id == v.id);
  }
}
