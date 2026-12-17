import 'package:material_ui/material_ui.dart';

import '../models/cita.dart';
import '../models/cita_profesional.dart';
import '../utils/date_formatter.dart';
import 'sigac_status_badge.dart';
import '../config/app_colors.dart';

class SigacAppointmentCard extends StatelessWidget {
  final String estado;
  final DateTime fechaCita;
  final String titulo;
  final String? subtitulo;
  final String? persona;
  final String sede;
  final String? consultorio;
  final String? observaciones;
  final int? reprogramacionesRestantes;
  final Widget? action;

  const SigacAppointmentCard({
    super.key,
    required this.estado,
    required this.fechaCita,
    required this.titulo,
    required this.sede,
    this.subtitulo,
    this.persona,
    this.consultorio,
    this.observaciones,
    this.reprogramacionesRestantes,
    this.action,
  });

  factory SigacAppointmentCard.paciente({
    Key? key,
    required Cita cita,
    Widget? action,
  }) {
    return SigacAppointmentCard(
      key: key,
      estado: cita.estado,
      fechaCita: cita.fechaCita,
      titulo: cita.servicio?.nombre ?? 'Servicio médico',
      subtitulo: cita.tipoServicio?.nombre,
      persona: cita.profesional?.nombre ?? 'Profesional no disponible',
      sede: cita.sede?.nombre ?? 'Sede no disponible',
      consultorio: cita.consultorio,
      observaciones: cita.detalle,
      reprogramacionesRestantes: cita.estado == 'Pendiente'
          ? cita.reprogramacionesRestantes
          : null,
      action: action,
    );
  }

  factory SigacAppointmentCard.profesional({
    Key? key,
    required CitaProfesional cita,
    Widget? action,
  }) {
    return SigacAppointmentCard(
      key: key,
      estado: cita.estado,
      fechaCita: cita.fechaCita,
      titulo: cita.paciente?.nombre ?? 'Paciente no disponible',
      subtitulo: cita.servicio?.nombre ?? 'Servicio médico',
      sede: cita.sede?.nombre ?? 'Sede no disponible',
      consultorio: cita.consultorio,
      action: action,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SigacStatusBadge(estado: estado),
                const Spacer(),
                Icon(Icons.calendar_month_outlined, color: colors.primary),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              titulo,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.headingFor(context),
              ),
            ),

            if (subtitulo != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitulo!,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),

            _information(
              context,
              Icons.calendar_today_outlined,
              DateFormatter.fecha(fechaCita),
            ),

            _information(
              context,
              Icons.access_time,
              DateFormatter.fecha(fechaCita),
            ),

            if (persona != null)
              _information(context, Icons.person_outline, persona!),

            _information(context, Icons.location_on_outlined, sede),

            if (consultorio?.isNotEmpty == true)
              _information(
                context,
                Icons.meeting_room_outlined,
                'Consultorio $consultorio',
              ),

            if (observaciones != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Observaciones',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingFor(context),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                observaciones!,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],

            if (reprogramacionesRestantes != null) ...[
              const SizedBox(height: 16),

              Text(
                'Reprogramaciones restantes: '
                '$reprogramacionesRestantes',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],

            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }

  Widget _information(BuildContext context, IconData icon, String value) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colors.onSurfaceVariant),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
