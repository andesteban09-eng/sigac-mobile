import 'package:calendar_view/calendar_view.dart';

import '../config/appointment_status_style.dart';
import '../models/cita_profesional.dart';
import '../utils/date_formatter.dart';

class ProfessionalCalendarAdapter {
  ProfessionalCalendarAdapter._();

  static CalendarEventData<CitaProfesional> convertir(CitaProfesional cita) {
    final inicio = DateFormatter.fechaHoraCalendario(cita.fechaCita);

    final (color, _) = AppointmentStatusStyle.colores(cita.estado);

    return CalendarEventData<CitaProfesional>(
      date: DateTime(inicio.year, inicio.month, inicio.day),
      title: cita.paciente?.nombre ?? 'Paciente',
      description: cita.servicio?.nombre ?? 'Servicio médico',
      startTime: inicio,
      endTime: inicio.add(const Duration(minutes: 30)),
      color: color,
      event: cita,
    );
  }

  static List<CalendarEventData<CitaProfesional>> convertirCitas(
    List<CitaProfesional> citas,
  ) {
    return citas.map(convertir).toList();
  }
}
