import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_app/features/events/data/event.dart';
import 'package:volunteer_app/features/events/data/events_repository.dart';
import 'package:volunteer_app/features/events/state/events_provider.dart';

void main() {
  late EventsProvider provider;

  setUp(() async {
    provider = EventsProvider(InMemoryEventsRepository());
    await provider.load();
  });

  test('loads hardcoded events', () {
    expect(provider.loading, isFalse);
    expect(provider.error, isNull);
    expect(provider.all, hasLength(6));
  });

  test('filters by category and search query', () {
    provider.setCategory('Ecology');
    expect(provider.visible.every((e) => e.category == 'Ecology'), isTrue);

    provider.setCategory('All events');
    provider.setQuery('library');
    expect(provider.visible.single.title, 'Reading Buddies');
  });

  test('sorts by title and by free spots', () {
    provider.setSort(EventSort.title);
    final titles = provider.visible.map((e) => e.title).toList();
    expect(titles, [...titles]..sort());

    provider.setSort(EventSort.availability);
    final spots = provider.visible.map((e) => e.spotsLeft).toList();
    expect(spots, [...spots]..sort((a, b) => b.compareTo(a)));
  });

  test('creates and deletes an event', () async {
    final draft = Event(
      id: '', title: 'Test event', category: 'Charity',
      start: DateTime(2026, 12, 20, 10), end: DateTime(2026, 12, 20, 12),
      location: 'Lviv', capacity: 10,
    );
    expect(await provider.save(draft), isTrue);
    final created = provider.all.firstWhere((e) => e.title == 'Test event');
    expect(created.id, isNotEmpty);

    expect(await provider.remove(created.id), isTrue);
    expect(provider.all.any((e) => e.id == created.id), isFalse);
  });
}
