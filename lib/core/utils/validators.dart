/// Валідатори для TextFormField. Повертають текст помилки або null.
class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? name(String? v) {
    final r = required(v, 'Full name');
    if (r != null) return r;
    return v!.trim().length < 2 ? 'Name must be at least 2 characters' : null;
  }

  static String? email(String? v) {
    final r = required(v, 'Email');
    if (r != null) return r;
    return _email.hasMatch(v!.trim()) ? null : 'Enter a valid email address';
  }

  /// Для реєстрації та зміни пароля: щонайменше 8 символів, літера і цифра.
  static String? newPassword(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'At least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use at least one letter and one digit';
    }
    return null;
  }

  /// Для входу достатньо, щоб пароль був введений.
  static String? loginPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Password is required' : null;

  static String? Function(String?) confirm(String Function() original) =>
      (v) => v != original() ? 'Passwords do not match' : null;

  /// Порожнє значення допустиме; інакше потрібне HTTPS-посилання.
  static String? httpsUrl(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final u = Uri.tryParse(v.trim());
    return (u != null && u.scheme == 'https' && u.host.isNotEmpty) ? null : 'Enter a valid https:// link';
  }
}
