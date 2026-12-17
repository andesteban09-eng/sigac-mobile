import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/horario_disponible.dart';
import '../utils/date_formatter.dart';

import 'sigac_available_slot_card.dart';

class SigacAvailableSlotsSheet extends StatelessWidget {
  final String fecha;
  final List<HorarioDisponible> horarios;
  final int? idHorarioSeleccionado;

  const SigacAvailableSlotsSheet({
    super.key,
    required this.fecha,
    required this.horarios,
    this.idHorarioSeleccionado,
  });

  static Future<HorarioDisponible?> show(
    BuildContext context, {
    required String fecha,
    required List<HorarioDisponible> horarios,
    int? idHorarioSeleccionado,
  }) {
    return showModalBottomSheet<HorarioDisponible>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (context) {
        return SigacAvailableSlotsSheet(
          fecha: fecha,
          horarios: horarios,
          idHorarioSeleccionado: idHorarioSeleccionado,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.35,
      maxChildSize: 0.90,

      builder: (context, scrollController) {
        return SafeArea(
          top: false,

          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 16, 16),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Horarios disponibles',
                            style: TextStyle(
                              color: AppColors.headingFor(context),
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            DateFormatter.fechaCalendario(
                              DateTime.parse(fecha),
                            ),
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            horarios.length == 1
                                ? '1 horario disponible'
                                : '${horarios.length} horarios disponibles',
                            style: TextStyle(
                              color: AppColors.infoFor(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      tooltip: 'Cerrar',

                      onPressed: () {
                        Navigator.of(context).pop();
                      },

                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              Expanded(
                child: ListView.separated(
                  controller: scrollController,

                  padding: const EdgeInsets.all(20),

                  itemCount: horarios.length,

                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 12);
                  },

                  itemBuilder: (context, index) {
                    final horario = horarios[index];

                    return SigacAvailableSlotCard(
                      horario: horario,

                      seleccionado: idHorarioSeleccionado == horario.id,

                      onTap: () {
                        Navigator.of(context).pop(horario);
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),

                child: Text(
                  'Selecciona el horario de tu preferencia.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
