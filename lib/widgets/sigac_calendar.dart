import 'package:material_ui/material_ui.dart';

import '../utils/date_formatter.dart';

class SigacCalendar extends StatelessWidget {
  final DateTime mes;

  final Set<String> fechasDisponibles;

  final String? fechaSeleccionada;

  final bool isLoading;

  final VoidCallback? onMesAnterior;
  final VoidCallback? onMesSiguiente;

  final ValueChanged<String> onFechaSeleccionada;

  const SigacCalendar({
    super.key,
    required this.mes,
    required this.fechasDisponibles,
    required this.fechaSeleccionada,
    required this.onFechaSeleccionada,
    this.onMesAnterior,
    this.onMesSiguiente,
    this.isLoading = false,
  });

  static const _diasSemana = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final primerDia = DateTime(mes.year, mes.month);

    final colors = Theme.of(context).colorScheme;

    final totalDias = DateTime(mes.year, mes.month + 1, 0).day;

    final desplazamiento = primerDia.weekday - DateTime.monday;

    final totalCeldas = ((desplazamiento + totalDias) / 7).ceil() * 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),

        child: Column(
          children: [
            _encabezado(context),

            const SizedBox(height: 12),

            Row(
              children: [
                for (final dia in _diasSemana)
                  Expanded(
                    child: Center(
                      child: Text(
                        dia,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            GridView.builder(
              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              itemCount: totalCeldas,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),

              itemBuilder: (context, index) {
                final dia = index - desplazamiento + 1;

                if (dia < 1 || dia > totalDias) {
                  return const SizedBox.shrink();
                }

                return _celdaDia(context, dia);
              },
            ),

            const SizedBox(height: 12),

            const Divider(),

            const SizedBox(height: 8),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,

              children: [
                _leyenda(context, colors.secondaryContainer, 'Disponible'),

                _leyenda(context, colors.primary, 'Seleccionada'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        IconButton(
          onPressed: isLoading ? null : onMesAnterior,

          tooltip: 'Mes anterior',

          icon: const Icon(Icons.chevron_left),
        ),

        Expanded(
          child: Text(
            '${DateFormatter.nombreMes(mes)} '
            '${mes.year}',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),

        IconButton(
          onPressed: isLoading ? null : onMesSiguiente,

          tooltip: 'Mes siguiente',

          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _celdaDia(BuildContext context, int dia) {
    final colors = Theme.of(context).colorScheme;

    final fecha = DateTime(mes.year, mes.month, dia);

    final fechaIso = DateFormatter.fechaIso(fecha);

    final disponible = fechasDisponibles.contains(fechaIso);

    final seleccionado = fechaSeleccionada == fechaIso;

    final esHoy =
        fechaIso == DateFormatter.fechaIso(DateFormatter.hoyColombia());

    final habilitado = disponible && !isLoading;

    final colorFondo = seleccionado
        ? colors.primary
        : disponible
        ? colors.secondaryContainer
        : Colors.transparent;

    final colorTexto = seleccionado
        ? colors.onPrimary
        : disponible
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant.withValues(alpha: 0.65);
    return Semantics(
      button: true,
      enabled: habilitado,
      selected: seleccionado,

      label:
          '${DateFormatter.fechaCalendario(fecha)}, '
          '${disponible ? 'disponible' : 'no disponible'}',

      child: Material(
        color: colorFondo,

        shape: CircleBorder(
          side: esHoy && !seleccionado
              ? BorderSide(color: colors.secondary)
              : BorderSide.none,
        ),

        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: habilitado ? () => onFechaSeleccionada(fechaIso) : null,

          child: Center(
            child: Text(
              dia.toString(),

              style: TextStyle(
                color: colorTexto,
                fontSize: 14,
                fontWeight: disponible ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _leyenda(BuildContext context, Color color, String texto) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          width: 9,
          height: 9,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 6),

        Text(
          texto,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }
}
