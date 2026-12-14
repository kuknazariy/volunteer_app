const kCategories = ['Ecology', 'Charity', 'Community', 'Education'];

class Event {
  final String id; // порожній id означає новий (ще не збережений) захід
  final String title;
  final String category;
  final DateTime start;
  final DateTime end;
  final String location;
  final String description;
  final int registered;
  final int capacity;
  final bool isDraft;
  final String organizerId; // uid автора (використовується в Firestore Rules)
  final String? coverUrl; // посилання на обкладинку у хмарному сховищі

  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.start,
    required this.end,
    required this.location,
    this.description = '',
    this.registered = 0,
    this.capacity = 30,
    this.isDraft = false,
    this.organizerId = '',
    this.coverUrl,
  });

  int get spotsLeft => capacity - registered;

  Event copyWith({
    String? title,
    String? category,
    DateTime? start,
    DateTime? end,
    String? location,
    String? description,
    int? registered,
    int? capacity,
    bool? isDraft,
    String? coverUrl,
  }) =>
      Event(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        start: start ?? this.start,
        end: end ?? this.end,
        location: location ?? this.location,
        description: description ?? this.description,
        registered: registered ?? this.registered,
        capacity: capacity ?? this.capacity,
        isDraft: isDraft ?? this.isDraft,
        organizerId: organizerId,
        coverUrl: coverUrl ?? this.coverUrl,
      );
}
