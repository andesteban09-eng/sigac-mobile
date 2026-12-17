import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/cita.dart';

import 'sigac_appointment_card.dart';

enum PatientAppointmentAction { editarDetalle, reprogramar, cancelar }

class SigacPatientAppointmentDetailSheet extends StatelessWidget {
  final Cita cita;
  final bool resultadoIncierto;

  const SigacPatientAppointmentDetailSheet({
    super.key,
    required this.cita,
    this.resultadoIncierto = false,
  });

  static Future<PatientAppointmentAction?> show(
    BuildContext context, {
    required Cita cita,
    bool resultadoIncierto = false,
  }) {
    return showModalBottomSheet<PatientAppointmentAction>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SigacPatientAppointmentDetailSheet(
        cita: cita,
        resultadoIncierto: resultadoIncierto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return SafeArea(
          top: false,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Detalle de la cita',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.headingFor(context),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SigacAppointmentCard.paciente(cita: cita),

              const SizedBox(height: 20),

              if (resultadoIncierto)
                Text(
                  'Existe una modificación cuyo resultado '
                  'no pudo confirmarse. Por seguridad, '
                  'las acciones permanecen bloqueadas.',
                  style: TextStyle(color: AppColors.warningFor(context)),
                )
              else if (!cita.puedeGestionar)
                Text(
                  'Esta cita ya no admite modificaciones.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                )
              else ...[
                Text(
                  'Gestionar cita',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(context),
                  ),
                ),
                const SizedBox(height: 12),

                if (cita.puedeEditarDetalle)
                  _accion(
                    context,
                    icon: Icons.edit_outlined,
                    titulo: 'Editar observaciones',
                    descripcion: 'Modificar información adicional.',
                    accion: PatientAppointmentAction.editarDetalle,
                  ),

                if (cita.puedeReprogramar)
                  _accion(
                    context,
                    icon: Icons.edit_calendar_outlined,
                    titulo: 'Reprogramar cita',
                    descripcion:
                        '${cita.reprogramacionesRestantes} '
                        'reprogramaciones disponibles.',
                    accion: PatientAppointmentAction.reprogramar,
                  ),

                if (cita.puedeCancelar)
                  _accion(
                    context,
                    icon: Icons.event_busy_outlined,
                    titulo: 'Cancelar cita',
                    descripcion: 'Cancelar definitivamente esta cita.',
                    accion: PatientAppointmentAction.cancelar,
                    destructiva: true,
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _accion(
    BuildContext context, {
    required IconData icon,
    required String titulo,
    required String descripcion,
    required PatientAppointmentAction accion,
    bool destructiva = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    final foreground = destructiva
        ? AppColors.dangerFor(context)
        : colors.onPrimaryContainer;

    final background = destructiva
        ? AppColors.dangerBackgroundFor(context)
        : colors.primaryContainer;

    final titleColor = destructiva
        ? AppColors.dangerFor(context)
        : AppColors.headingFor(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),

      leading: Container(
        width: 44,
        height: 44,

        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),

        child: Icon(icon, color: foreground),
      ),

      title: Text(
        titulo,
        style: TextStyle(color: titleColor, fontWeight: FontWeight.w600),
      ),

      subtitle: Text(
        descripcion,
        style: TextStyle(color: colors.onSurfaceVariant),
      ),

      trailing: Icon(Icons.chevron_right, color: colors.onSurfaceVariant),

      onTap: () => Navigator.of(context).pop(accion),
    );
  }
}
