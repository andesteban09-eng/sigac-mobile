import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

class SigacStatusBadge extends StatelessWidget {
  final String estado;

  const SigacStatusBadge({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final (Color foreground, Color background) = switch (estado.toLowerCase()) {
      'pendiente' => (AppColors.warning, AppColors.warningBackground),
      'confirmada' => (AppColors.info, AppColors.infoBackground),
      'realizada' => (AppColors.success, AppColors.successBackground),
      'cancelada' => (AppColors.danger, AppColors.dangerBackground),
      'noasistio' => (AppColors.neutral, AppColors.neutralBackground),
      _ => (AppColors.neutral, AppColors.neutralBackground),
    };

    final label = estado.toLowerCase() == 'noasistio' ? 'No asistió' : estado;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
