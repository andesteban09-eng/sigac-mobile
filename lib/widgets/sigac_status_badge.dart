import 'package:material_ui/material_ui.dart';

import '../config/appointment_status_style.dart';

class SigacStatusBadge extends StatelessWidget {
  final String estado;

  const SigacStatusBadge({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = AppointmentStatusStyle.colores(
      estado,
      brightness: Theme.of(context).brightness,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppointmentStatusStyle.etiqueta(estado),
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
