import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/cita_profesional.dart';
import 'sigac_appointment_card.dart';
import '../controllers/auth_controller.dart';
import '../controllers/citas_profesional_controller.dart';
import 'sigac_complete_appointment_action.dart';

class SigacAppointmentDetailSheet extends StatelessWidget {
  final List<CitaProfesional> citas;

  final AuthController authController;

  final CitasProfesionalController citasController;

  final Future<void> Function() onAppointmentsChanged;

  const SigacAppointmentDetailSheet({
    super.key,
    required this.citas,
    required this.authController,
    required this.citasController,
    required this.onAppointmentsChanged,
  });
  static Future<void> show(
    BuildContext context, {
    required List<CitaProfesional> citas,
    required AuthController authController,
    required CitasProfesionalController citasController,
    required Future<void> Function() onAppointmentsChanged,
  }) async {
    if (citas.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.backgroundFor(context),

      builder: (sheetContext) {
        return SigacAppointmentDetailSheet(
          citas: citas,
          authController: authController,
          citasController: citasController,
          onAppointmentsChanged: () async {
            if (sheetContext.mounted) {
              Navigator.of(sheetContext).pop();
            }

            await onAppointmentsChanged();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),

        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),

          children: [
            Text(
              citas.length == 1 ? 'Detalle de la cita' : 'Citas programadas',

              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Horarios correspondientes a Colombia.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            const SizedBox(height: 16),

            for (final cita in citas) ...[
              SigacAppointmentCard.profesional(
                cita: cita,

                action: SigacCompleteAppointmentAction(
                  cita: cita,
                  authController: authController,
                  controller: citasController,
                  onChanged: onAppointmentsChanged,
                ),
              ),

              const SizedBox(height: 12),
            ],

            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
  }
}
