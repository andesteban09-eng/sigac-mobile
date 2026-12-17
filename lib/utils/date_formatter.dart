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

  static DateTime hoyColombia() {
    final ahora = _colombia(DateTime.now());

    return DateTime(ahora.year, ahora.month, ahora.day);
  }

  static String fechaIso(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static String nombreMes(DateTime date) {
    final nombre = _months[date.month - 1];

    return '${nombre[0].toUpperCase()}${nombre.substring(1)}';
  }

  static String fechaCalendario(DateTime date) {
    return '${date.day} de '
        '${_months[date.month - 1]} '
        'de ${date.year}';
  }

  static DateTime fechaHoraCalendario(DateTime date) {
    final colombia = _colombia(date);

    return DateTime(
      colombia.year,
      colombia.month,
      colombia.day,
      colombia.hour,
      colombia.minute,
      colombia.second,
    );
  }
}
