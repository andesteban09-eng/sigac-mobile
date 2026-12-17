import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../models/cita.dart';
import '../../../widgets/sigac_appointment_card.dart';

class CitaExitosaView extends StatelessWidget {
  final Cita cita;
  final VoidCallback onVolverInicio;
  final VoidCallback onAgendarOtra;

  const CitaExitosaView({
    super.key,
    required this.cita,
    required this.onVolverInicio,
    required this.onAgendarOtra,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),

        Center(
          child: Container(
            width: 96,
            height: 96,

            decoration: BoxDecoration(
              color: AppColors.successBackgroundFor(context),
              shape: BoxShape.circle,
            ),

            child: Icon(
              Icons.check_circle_outline,
              size: 60,
              color: AppColors.successFor(context),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          '¡Cita agendada!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Tu cita ha sido registrada correctamente '
          'en SIGAC.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 24),

        Text(
          'Cita #${cita.id}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 12),

        SigacAppointmentCard.paciente(cita: cita),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Icon(Icons.info_outline, color: AppColors.infoFor(context)),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    'Tu cita se encuentra pendiente. '
                    'Recuerda presentarte en la sede '
                    'en la fecha y hora programadas.',
                    style: TextStyle(color: colors.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        FilledButton.icon(
          onPressed: onVolverInicio,
          icon: const Icon(Icons.home_outlined),
          label: const Text('Volver al inicio'),
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: onAgendarOtra,
          icon: const Icon(Icons.calendar_month_outlined),
          label: const Text('Agendar otra cita'),
        ),
      ],
    );
  }
}
