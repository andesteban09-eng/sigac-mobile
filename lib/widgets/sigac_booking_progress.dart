import 'package:material_ui/material_ui.dart';

class SigacBookingProgress extends StatelessWidget {
  final int paso;

  const SigacBookingProgress({super.key, required this.paso});

  static const _titulos = [
    'Tipo de servicio',
    'Servicio',
    'Disponibilidad',
    'Confirmación',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _titulos[paso],
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Text(
              'Paso ${paso + 1} de ${_titulos.length}',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: List.generate(_titulos.length, (index) {
            return Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(
                  right: index == _titulos.length - 1 ? 0 : 5,
                ),
                decoration: BoxDecoration(
                  color: index <= paso
                      ? colors.secondary
                      : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
