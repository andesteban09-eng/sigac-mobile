import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/agendamiento_controller.dart';
import '../../../widgets/sigac_selection_card.dart';

class ServicioView extends StatefulWidget {
  final AgendamientoController controller;

  const ServicioView({super.key, required this.controller});

  @override
  State<ServicioView> createState() => _ServicioViewState();
}

class _ServicioViewState extends State<ServicioView> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final controller = widget.controller;

    final servicios = controller.servicios
        .where(
          (servicio) =>
              servicio.nombre.toLowerCase().contains(_busqueda.toLowerCase()),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(24),

      children: [
        Text(
          controller.tipoSeleccionado?.nombre ?? '',
          style: TextStyle(
            color: AppColors.infoFor(context),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Selecciona el servicio',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Consulta los servicios y sus requisitos.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),

        const SizedBox(height: 24),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Buscar servicio',
            prefixIcon: Icon(Icons.search),
          ),

          onChanged: (value) {
            setState(() {
              _busqueda = value.trim();
            });
          },
        ),

        const SizedBox(height: 20),

        if (servicios.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              _busqueda.isEmpty
                  ? 'No hay servicios disponibles.'
                  : 'No encontramos servicios que coincidan con tu búsqueda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),

        for (final servicio in servicios) ...[
          SigacSelectionCard(
            titulo: servicio.nombre,

            descripcion:
                servicio.prerequisitos == null ||
                    servicio.prerequisitos!.isEmpty
                ? 'Prerrequisitos no especificados.'
                : 'Prerrequisitos: ${servicio.prerequisitos}',

            informacionAdicional: servicio.precio == null
                ? 'Precio por consultar'
                : '\$${servicio.precio} COP',

            icon: Icons.medical_information_outlined,

            seleccionado: controller.servicioSeleccionado?.id == servicio.id,

            onTap: () {
              controller.seleccionarServicio(servicio);
            },
          ),

          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
