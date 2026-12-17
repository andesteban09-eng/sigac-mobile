import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/citas_profesional_controller.dart';
import '../../models/cita_profesional.dart';
import '../../widgets/sigac_appointment_card.dart';
import '../../widgets/sigac_complete_appointment_action.dart';
import '../shared/citas_view.dart';

class CitasProfesionalView extends StatelessWidget {
  final AuthController authController;
  final CitasProfesionalController controller;
  final Future<void> Function() onAppointmentsChanged;

  const CitasProfesionalView({
    super.key,
    required this.authController,
    required this.controller,
    required this.onAppointmentsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CitasView<CitaProfesional>(
      authController: authController,
      controller: controller,
      rol: 'profesional',
      itemBuilder: (context, cita) {
        return SigacAppointmentCard.profesional(
          key: ValueKey(cita.id),
          cita: cita,
          action: SigacCompleteAppointmentAction(
            key: ValueKey(cita.id),
            cita: cita,
            authController: authController,
            controller: controller,
            onChanged: onAppointmentsChanged,
          ),
        );
      },
    );
  }
}
