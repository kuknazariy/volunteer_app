/// Форматування дати й часу без сторонніх бібліотек.
class Fmt {
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  static const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  static String monShort(DateTime d) => _months[d.month - 1].substring(0, 3).toUpperCase();
  static String wdShort(DateTime d) => _weekdays[d.weekday - 1].substring(0, 3).toUpperCase();

  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  static String range(DateTime s, DateTime e) => '${time(s)} – ${time(e)}';

  static String dateDots(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  static String dateLong(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}, ${d.year}';

  static String dateTimeShort(DateTime d) =>
      '${_months[d.month - 1].substring(0, 3)} ${d.day}, ${time(d)}';
}
