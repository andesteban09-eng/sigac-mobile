import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/agendamiento_controller.dart';

import '../../../utils/date_formatter.dart';

import '../../../widgets/sigac_calendar.dart';
import '../../../widgets/sigac_available_slot_card.dart';
import '../../../widgets/sigac_available_slots_sheet.dart';

class DisponibilidadView extends StatelessWidget {
  final AgendamientoController controller;

  final VoidCallback onMesAnterior;
  final VoidCallback onMesSiguiente;

  const DisponibilidadView({
    super.key,
    required this.controller,
    required this.onMesAnterior,
    required this.onMesSiguiente,
  });

  Future<void> _mostrarHorarios(BuildContext context, String fecha) async {
    if (controller.isLoading) return;

    final disponibilidad = controller.disponibilidad;

    if (disponibilidad == null || !disponibilidad.tieneDisponibilidad(fecha)) {
      return;
    }

    final horarios = disponibilidad.horariosPorFecha(fecha);

    if (horarios.isEmpty) return;

    final horario = await SigacAvailableSlotsSheet.show(
      context,

      fecha: fecha,

      horarios: horarios,

      idHorarioSeleccionado: controller.horarioSeleccionado?.id,
    );

    if (!context.mounted || horario == null) {
      return;
    }

    // Descartar resultados si la disponibilidad
    // cambió mientras el modal estaba abierto.

    if (!identical(controller.disponibilidad, disponibilidad)) {
      return;
    }

    if (controller.paso != 2 || controller.isLoading) {
      return;
    }

    controller.seleccionarFecha(fecha);

    controller.seleccionarHorario(horario);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final horario = controller.horarioSeleccionado;
    return ListView(
      padding: const EdgeInsets.all(24),

      children: [
        Text(
          'Elige tu horario',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          controller.servicioSeleccionado?.nombre ?? '',
          style: TextStyle(
            fontSize: 15,
            color: AppColors.infoFor(context),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Toca una fecha disponible para consultar '
          'sus horarios.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),

        const SizedBox(height: 24),

        SigacCalendar(
          mes: controller.mesVisible,

          fechasDisponibles: controller.fechasDisponibles,

          fechaSeleccionada: controller.fechaSeleccionada,

          isLoading: controller.isLoading,

          onMesAnterior: controller.puedeRetrocederMes ? onMesAnterior : null,

          onMesSiguiente: controller.puedeAvanzarMes ? onMesSiguiente : null,

          onFechaSeleccionada: (fecha) {
            _mostrarHorarios(context, fecha);
          },
        ),

        const SizedBox(height: 20),

        if (controller.isLoading)
          LinearProgressIndicator(color: colors.secondary)
        else if (controller.fechasDisponibles.isEmpty)
          _mensaje(
            context,
            icon: Icons.event_busy_outlined,
            titulo: 'Sin disponibilidad',
            descripcion:
                'No hay horarios disponibles durante '
                'este mes. Consulta el mes siguiente.',
          )
        else if (horario == null)
          _mensaje(
            context,
            icon: Icons.touch_app_outlined,
            titulo: 'Selecciona una fecha',
            descripcion:
                'Se abrirá una ventana con los '
                'horarios disponibles.',
          )
        else ...[
          Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: AppColors.successFor(context),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Horario seleccionado',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(context),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            DateFormatter.fechaCalendario(DateTime.parse(horario.fecha)),
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          SigacAvailableSlotCard(
            horario: horario,

            seleccionado: true,

            onTap: () {
              _mostrarHorarios(context, horario.fecha);
            },
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              _mostrarHorarios(context, horario.fecha);
            },

            icon: const Icon(Icons.edit_calendar),

            label: const Text('Cambiar horario'),
          ),
        ],
      ],
    );
  }

  Widget _mensaje(
    BuildContext context, {
    required IconData icon,
    required String titulo,
    required String descripcion,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 40, color: colors.primary),

            const SizedBox(height: 12),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.headingFor(context),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              descripcion,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
