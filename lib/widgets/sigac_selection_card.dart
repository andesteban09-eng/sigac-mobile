import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

class SigacSelectionCard extends StatelessWidget {
  final String titulo;
  final String? descripcion;
  final String? informacionAdicional;

  final IconData icon;
  final bool seleccionado;

  final VoidCallback? onTap;

  const SigacSelectionCard({
    super.key,
    required this.titulo,
    required this.icon,
    required this.seleccionado,
    required this.onTap,
    this.descripcion,
    this.informacionAdicional,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final foreground = seleccionado
        ? colors.onSecondaryContainer
        : colors.onSurface;

    final muted = seleccionado
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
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

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Container(
                  width: 46,
                  height: 46,

                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),

                  child: Icon(icon, color: colors.onPrimaryContainer, size: 24),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        titulo,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      if (descripcion != null && descripcion!.isNotEmpty) ...[
                        const SizedBox(height: 6),

                        Text(
                          descripcion!,
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ],

                      if (informacionAdicional != null) ...[
                        const SizedBox(height: 8),

                        Text(
                          informacionAdicional!,
                          style: TextStyle(
                            color: seleccionado
                                ? colors.onSecondaryContainer
                                : AppColors.infoFor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 10),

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
          ),
        ),
      ),
    );
  }
}
