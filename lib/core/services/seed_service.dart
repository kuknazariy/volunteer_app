import 'package:cloud_firestore/cloud_firestore.dart';

/// Одноразово наповнює порожню базу демонстраційними даними
/// (щоб після першого входу в Firestore були заходи, завдання й волонтери).
class SeedService {
  SeedService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  Future<void> seedIfEmpty(String organizerId) async {
    final probe = await _db.collection('events').limit(1).get();
    if (probe.docs.isNotEmpty) return;

    Timestamp t(int d, int h, [int m = 0]) => Timestamp.fromDate(DateTime(2026, 10, d, h, m));
    final events = <Map<String, dynamic>>[
      {'title': 'Riverside Community Cleanup', 'category': 'Ecology', 'start': t(24, 9), 'end': t(24, 12), 'location': 'Tom McCall Waterfront Park', 'description': "Join neighbors to collect litter, sort recyclables, and care for the riverfront. All experience levels are welcome; supplies and a safety briefing are included.", 'registered': 24, 'capacity': 30},
      {'title': 'Community Pantry: Pack & Share', 'category': 'Charity', 'start': t(25, 10), 'end': t(25, 13), 'location': 'Northeast Community Center', 'description': 'Pack food boxes for neighbors in need.', 'registered': 18, 'capacity': 25},
      {'title': 'Plant a Greener Portland', 'category': 'Ecology', 'start': t(31, 9, 30), 'end': t(31, 12, 30), 'location': 'Laurelhurst Park', 'description': 'Plant native trees and shrubs together.', 'registered': 16, 'capacity': 20},
      {'title': 'Reading Buddies', 'category': 'Education', 'start': t(27, 16), 'end': t(27, 18), 'location': 'Central Library', 'description': 'Read with children from the neighborhood school.', 'registered': 9, 'capacity': 15},
    ];
    final ids = <String>[];
    for (final e in events) {
      final ref = await _db.collection('events').add({...e, 'isDraft': false, 'organizerId': organizerId, 'coverUrl': null});
      ids.add(ref.id);
    }
    final first = ids.first;
    final volunteers = [
      ('Maya Chen', 'maya.chen@gmail.com', 'Event organizer', 'Confirmed'),
      ('Jordan Ellis', 'jordan.ellis@gmail.com', 'Team lead', 'Attended'),
      ('Sofia Ramirez', 'sofia.ramirez@gmail.com', 'Volunteer', 'Confirmed'),
      ('Alex Morgan', 'alex.morgan@gmail.com', 'Volunteer', 'Confirmed'),
      ('Priya Shah', 'priya.shah@gmail.com', 'Check-in lead', 'Attended'),
      ('Sam Wilson', 'sam.wilson@gmail.com', 'Volunteer', 'Confirmed'),
    ];
    for (final v in volunteers) {
      await _db.collection('events').doc(first).collection('volunteers').add({'eventId': first, 'name': v.$1, 'email': v.$2, 'role': v.$3, 'status': v.$4});
    }
    final tasks = [
      ('Volunteer care', 'Set up refreshment station', 'Prepare water, coffee, and snacks.', Timestamp.fromDate(DateTime(2026, 10, 24, 8, 45)), ['Sam Wilson', 'Sofia Ramirez'], 'todo', false),
      ('Documentation', 'Photograph our impact', 'Capture before-and-after photos of each zone.', Timestamp.fromDate(DateTime(2026, 10, 24, 9)), ['Jordan Ellis'], 'todo', false),
      ('Coordination', 'Set up volunteer check-in', 'Confirm attendance and hand out name tags.', Timestamp.fromDate(DateTime(2026, 10, 24, 8, 30)), ['Priya Shah', 'Maya Chen'], 'inProgress', true),
      ('Logistics', 'Distribute cleanup supplies', 'Place gloves, grabbers, and sorting bags.', Timestamp.fromDate(DateTime(2026, 10, 24, 8, 45)), ['Jordan Ellis', 'Alex Morgan'], 'inProgress', false),
      ('Logistics', 'Confirm equipment pickup', 'Collect cleanup kits from the supply team.', Timestamp.fromDate(DateTime(2026, 10, 23, 16)), ['Sam Wilson'], 'completed', false),
    ];
    for (final k in tasks) {
      await _db.collection('tasks').add({'eventId': first, 'category': k.$1, 'title': k.$2, 'description': k.$3, 'due': k.$4, 'assignees': k.$5, 'comments': 0, 'status': k.$6, 'urgent': k.$7});
    }
  }
}
