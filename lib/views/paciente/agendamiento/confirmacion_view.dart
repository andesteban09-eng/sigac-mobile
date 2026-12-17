import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';

import '../../../controllers/agendamiento_controller.dart';

import '../../../utils/date_formatter.dart';

class ConfirmacionView extends StatelessWidget {
  final AgendamientoController controller;

  const ConfirmacionView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tipo = controller.tipoSeleccionado;
    final servicio = controller.servicioSeleccionado;
    final horario = controller.horarioSeleccionado;

    if (tipo == null || servicio == null || horario == null) {
      return const Center(
        child: Text(
          'Debes completar la selección de tu cita.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),

      children: [
        Text(
          'Confirma tu cita',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Revisa la información antes de agendar.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),

        const SizedBox(height: 24),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  tipo.nombre,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  servicio.nombre,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(context),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  servicio.precio == null
                      ? 'Precio por consultar'
                      : '\$${servicio.precio} COP',

                  style: TextStyle(
                    color: AppColors.infoFor(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 16),

                const Divider(),

                const SizedBox(height: 16),

                _dato(
                  context,
                  Icons.calendar_today_outlined,
                  'Fecha',
                  DateFormatter.fechaCalendario(DateTime.parse(horario.fecha)),
                ),

                _dato(
                  context,
                  Icons.access_time,
                  'Hora',
                  DateFormatter.hora(horario.fechaHora),
                ),

                _dato(
                  context,
                  Icons.person_outline,
                  'Profesional',
                  horario.profesional.nombre,
                ),

                _dato(
                  context,
                  Icons.location_on_outlined,
                  'Sede',
                  horario.sede.nombre,
                ),

                if (horario.sede.ciudad?.isNotEmpty == true)
                  _dato(
                    context,
                    Icons.location_city_outlined,
                    'Ciudad',
                    horario.sede.ciudad!,
                  ),

                if (horario.sede.direccion?.isNotEmpty == true)
                  _dato(
                    context,
                    Icons.map_outlined,
                    'Dirección',
                    horario.sede.direccion!,
                  ),

                if (horario.consultorio?.isNotEmpty == true)
                  _dato(
                    context,
                    Icons.meeting_room_outlined,
                    'Consultorio',
                    horario.consultorio!,
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      color: AppColors.infoFor(context),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Prerrequisitos',
                        style: TextStyle(
                          color: AppColors.headingFor(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  servicio.prerequisitos == null ||
                          servicio.prerequisitos!.trim().isEmpty
                      ? 'Prerrequisitos no especificados.'
                      : servicio.prerequisitos!,

                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Observaciones (opcional)',
          style: TextStyle(
            color: AppColors.headingFor(context),
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),

        const SizedBox(height: 10),

        TextFormField(
          initialValue: controller.detalle,

          enabled: !controller.isLoading && !controller.resultadoIncierto,

          maxLength: 100,

          minLines: 3,
          maxLines: 4,

          textCapitalization: TextCapitalization.sentences,

          decoration: const InputDecoration(
            hintText: 'Información adicional sobre tu cita...',
          ),

          onChanged: controller.actualizarDetalle,
        ),

        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: AppColors.infoFor(context),
              size: 20,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                'Verificaremos nuevamente la '
                'disponibilidad al confirmar tu cita.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dato(
    BuildContext context,
    IconData icon,
    String titulo,
    String valor,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, color: AppColors.infoFor(context), size: 21),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  valor,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
