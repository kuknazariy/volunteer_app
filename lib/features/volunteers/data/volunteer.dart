const kRoles = ['Event organizer', 'Team lead', 'Check-in lead', 'Volunteer'];
const kStatuses = ['Confirmed', 'Attended'];

class Volunteer {
  final String id; // порожній id означає нового
  final String eventId;
  final String name;
  final String email;
  final String role;
  final String status;

  const Volunteer({
    required this.id,
    required this.eventId,
    required this.name,
    required this.email,
    this.role = 'Volunteer',
    this.status = 'Confirmed',
  });

  String get initials {
    final p = name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.length == 1 ? p.first[0] : p.first[0] + p.last[0]).toUpperCase();
  }

  Volunteer copyWith({String? role, String? status}) => Volunteer(
        id: id, eventId: eventId, name: name, email: email,
        role: role ?? this.role, status: status ?? this.status,
      );
}
