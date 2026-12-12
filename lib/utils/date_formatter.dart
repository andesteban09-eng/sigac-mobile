class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static DateTime _colombia(DateTime date) {
    return date.toUtc().subtract(const Duration(hours: 5));
  }

  static String fecha(DateTime date) {
    final local = _colombia(date);

    return '${local.day} de '
        '${_months[local.month - 1]} '
        'de ${local.year}';
  }

  static String hora(DateTime date) {
    final local = _colombia(date);

    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;

    final minute = local.minute.toString().padLeft(2, '0');

    final period = local.hour < 12 ? 'a. m.' : 'p. m.';

    return '$hour:$minute $period';
  }
}
