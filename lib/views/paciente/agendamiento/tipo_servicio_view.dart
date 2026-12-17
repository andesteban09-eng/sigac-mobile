import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/agendamiento_controller.dart';
import '../../../widgets/sigac_selection_card.dart';

class TipoServicioView extends StatelessWidget {
  final AgendamientoController controller;

  const TipoServicioView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),

      children: [
        Text(
          '¿Qué atención necesitas?',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Selecciona el tipo de servicio que deseas consultar.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),

        const SizedBox(height: 24),

        if (controller.tipos.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.medical_services_outlined,
                    size: 48,
                    color: colors.onSurfaceVariant,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'No hay tipos de servicio disponibles.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),

        for (final tipo in controller.tipos) ...[
          SigacSelectionCard(
            titulo: tipo.nombre,
            descripcion: tipo.descripcion,
            icon: Icons.medical_services_outlined,

            seleccionado: controller.tipoSeleccionado?.id == tipo.id,

            onTap: () {
              controller.seleccionarTipo(tipo);
            },
          ),

          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
