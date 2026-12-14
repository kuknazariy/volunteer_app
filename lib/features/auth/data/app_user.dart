/// Модель користувача для інтерфейсу (UI не залежить від типів Firebase).
class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;

  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = false,
  });

  String get name {
    final n = displayName?.trim();
    return (n != null && n.isNotEmpty) ? n : email.split('@').first;
  }

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final s = parts.length == 1 ? parts.first[0] : parts.first[0] + parts.last[0];
    return s.toUpperCase();
  }
}
