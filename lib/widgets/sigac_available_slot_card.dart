import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../models/horario_disponible.dart';
import '../utils/date_formatter.dart';

class SigacAvailableSlotCard extends StatelessWidget {
  final HorarioDisponible horario;

  final bool seleccionado;

  final VoidCallback? onTap;

  const SigacAvailableSlotCard({
    super.key,
    required this.horario,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final foreground = seleccionado
        ? colors.onSecondaryContainer
        : colors.onSurface;
    return Semantics(
      selected: seleccionado,
      button: true,

      child: Material(
        color: seleccionado ? colors.secondaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),

          side: BorderSide(
            color: seleccionado
                ? colors.onSecondaryContainer
                : colors.outlineVariant,
            width: seleccionado ? 1.5 : 1,
          ),
        ),

        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: onTap,

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: seleccionado
                          ? colors.onSecondaryContainer
                          : AppColors.infoFor(context),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        DateFormatter.hora(horario.fechaHora),

                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                    ),
                    Icon(
                      seleccionado
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: seleccionado
                          ? colors.onSecondaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Divider(),

                const SizedBox(height: 8),

                _informacion(
                  context,
                  Icons.person_outline,
                  horario.profesional.nombre,
                ),

                const SizedBox(height: 10),

                _informacion(
                  context,
                  Icons.location_on_outlined,
                  horario.sede.nombre,
                ),

                if (horario.sede.ciudad?.isNotEmpty == true) ...[
                  const SizedBox(height: 8),

                  _informacion(
                    context,
                    Icons.location_city_outlined,
                    horario.sede.ciudad!,
                  ),
                ],

                if (horario.consultorio?.isNotEmpty == true) ...[
                  const SizedBox(height: 8),

                  _informacion(
                    context,
                    Icons.meeting_room_outlined,
                    'Consultorio ${horario.consultorio}',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _informacion(BuildContext context, IconData icon, String texto) {
    final colors = Theme.of(context).colorScheme;

    final foreground = seleccionado
        ? colors.onSecondaryContainer
        : colors.onSurface;

    final muted = seleccionado
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: muted),

        const SizedBox(width: 10),

        Expanded(
          child: Text(texto, style: TextStyle(fontSize: 14, color: foreground)),
        ),
      ],
    );
  }
}
