import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/citas_paciente_controller.dart';
import '../../models/cita.dart';
import '../../widgets/sigac_appointment_card.dart';
import '../../widgets/sigac_patient_appointment_actions.dart';
import '../shared/citas_view.dart';

class CitasPacienteView extends StatelessWidget {
  final AuthController authController;
  final CitasPacienteController controller;
  final Future<void> Function() onAppointmentsChanged;

  const CitasPacienteView({
    super.key,
    required this.authController,
    required this.controller,
    required this.onAppointmentsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CitasView<Cita>(
      authController: authController,
      controller: controller,
      rol: 'paciente',
      itemBuilder: (context, cita) {
        return SigacAppointmentCard.paciente(
          key: ValueKey(cita.id),
          cita: cita,
          action: SigacPatientAppointmentActions(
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
