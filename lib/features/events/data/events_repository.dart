import 'event.dart';

/// Інтерфейс репозиторію. Робоча реалізація - FirestoreEventsRepository,
/// InMemory залишено для тестів і роботи без мережі.
abstract class EventsRepository {
  Future<List<Event>> fetchEvents();
  Future<Event> create(Event event);
  Future<Event> update(Event event);
  Future<void> delete(String id);
}

/// Hardcoded-дані з імітацією мережевої затримки.
class InMemoryEventsRepository implements EventsRepository {
  final List<Event> _items = [
    Event(id: 'e1', title: 'Riverside Community Cleanup', category: 'Ecology', start: DateTime(2026, 10, 24, 9), end: DateTime(2026, 10, 24, 12), location: 'Tom McCall Waterfront Park', description: "Join neighbors to collect litter, sort recyclables, and care for the riverfront. We'll work in small teams along the waterfront, then come together for coffee. All experience levels are welcome; supplies and a safety briefing are included.", registered: 24, capacity: 30),
    Event(id: 'e2', title: 'Community Pantry: Pack & Share', category: 'Charity', start: DateTime(2026, 10, 25, 10), end: DateTime(2026, 10, 25, 13), location: 'Northeast Community Center', description: 'Pack food boxes for neighbors in need.', registered: 18, capacity: 25),
    Event(id: 'e3', title: 'Plant a Greener Portland', category: 'Ecology', start: DateTime(2026, 10, 31, 9, 30), end: DateTime(2026, 10, 31, 12, 30), location: 'Laurelhurst Park', description: 'Plant native trees and shrubs together.', registered: 16, capacity: 20),
    Event(id: 'e4', title: 'Reading Buddies', category: 'Education', start: DateTime(2026, 10, 27, 16), end: DateTime(2026, 10, 27, 18), location: 'Central Library', description: 'Read with children from the neighborhood school.', registered: 9, capacity: 15),
    Event(id: 'e5', title: 'Neighborhood Potluck', category: 'Community', start: DateTime(2026, 10, 28, 18), end: DateTime(2026, 10, 28, 20, 30), location: 'Sellwood Park', description: 'Bring a dish and meet your neighbors.', registered: 21, capacity: 40),
    Event(id: 'e6', title: 'Winter Coat Drive', category: 'Charity', start: DateTime(2026, 10, 29, 10), end: DateTime(2026, 10, 29, 15), location: 'Pioneer Courthouse Square', description: 'Collect and sort warm clothes.', registered: 12, capacity: 20),
  ];

  Future<void> _lag() => Future.delayed(const Duration(milliseconds: 500));

  @override
  Future<List<Event>> fetchEvents() async {
    await _lag();
    return List.of(_items);
  }

  @override
  Future<Event> create(Event event) async {
    await _lag();
    final created = Event(
      id: 'e${DateTime.now().microsecondsSinceEpoch}',
      title: event.title, category: event.category, start: event.start, end: event.end,
      location: event.location, description: event.description,
      registered: event.registered, capacity: event.capacity, isDraft: event.isDraft,
      organizerId: event.organizerId, coverUrl: event.coverUrl,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Event> update(Event event) async {
    await _lag();
    final i = _items.indexWhere((e) => e.id == event.id);
    if (i < 0) throw StateError('Event not found');
    _items[i] = event;
    return event;
  }

  @override
  Future<void> delete(String id) async {
    await _lag();
    _items.removeWhere((e) => e.id == id);
  }
}
