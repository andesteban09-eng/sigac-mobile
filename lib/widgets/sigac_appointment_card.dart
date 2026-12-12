import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/cita.dart';
import '../utils/date_formatter.dart';

import 'sigac_status_badge.dart';

class SigacAppointmentCard extends StatelessWidget {
  final Cita cita;

  const SigacAppointmentCard({super.key, required this.cita});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SigacStatusBadge(estado: cita.estado),
                const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.navy,
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              cita.servicio?.nombre ?? 'Servicio médico',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),

            if (cita.tipoServicio != null) ...[
              const SizedBox(height: 4),
              Text(
                cita.tipoServicio!.nombre,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],

            const SizedBox(height: 16),

            const Divider(),

            const SizedBox(height: 12),

            _information(
              Icons.calendar_today_outlined,
              DateFormatter.fecha(cita.fechaCita),
            ),

            _information(
              Icons.schedule_outlined,
              DateFormatter.hora(cita.fechaCita),
            ),

            _information(
              Icons.person_outline,
              cita.profesional?.nombre ?? 'Profesional no disponible',
            ),

            _information(
              Icons.location_on_outlined,
              cita.sede?.nombre ?? 'Sede no disponible',
            ),

            if (cita.consultorio != null)
              _information(
                Icons.meeting_room_outlined,
                'Consultorio ${cita.consultorio}',
              ),
          ],
        ),
      ),
    );
  }

  Widget _information(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
