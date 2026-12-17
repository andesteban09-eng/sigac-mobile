import 'dart:ui';

import 'app_colors.dart';

class AppointmentStatusStyle {
  AppointmentStatusStyle._();

  static (Color, Color) colores(
    String estado, {
    Brightness brightness = Brightness.light,
  }) {
    final dark = brightness == Brightness.dark;

    return switch (estado.toLowerCase()) {
      'pendiente' => (
        dark ? AppColors.darkWarning : AppColors.warning,
        dark ? AppColors.darkWarningBackground : AppColors.warningBackground,
      ),
      'confirmada' => (
        dark ? AppColors.darkInfo : AppColors.info,
        dark ? AppColors.darkInfoBackground : AppColors.infoBackground,
      ),
      'realizada' => (
        dark ? AppColors.darkSuccess : AppColors.success,
        dark ? AppColors.darkSuccessBackground : AppColors.successBackground,
      ),
      'cancelada' => (
        dark ? AppColors.darkDanger : AppColors.danger,
        dark ? AppColors.darkDangerBackground : AppColors.dangerBackground,
      ),
      _ => (
        dark ? AppColors.darkNeutral : AppColors.neutral,
        dark ? AppColors.darkNeutralBackground : AppColors.neutralBackground,
      ),
    };
  }

  static String etiqueta(String estado) {
    return estado.toLowerCase() == 'noasistio' ? 'No asistió' : estado;
  }
}
