import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Colores institucionales.
  static const Color navy = Color(0xFF0A2558);
  static const Color navyMedium = Color(0xFF1A3A7A);
  static const Color aqua = Color(0xFF00B4D8);
  static const Color aquaLight = Color(0xFF90E0EF);
  static const Color green = Color(0xFF28A745);

  // Superficies.
  static const Color background = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFF5F8FC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDCE6EF);

  // Textos.
  static const Color text = Color(0xFF222222);
  static const Color muted = Color(0xFF5B697C);

  // Estados semánticos.
  static const Color success = Color(0xFF15803D);
  static const Color successBackground = Color(0xFFE4F5EB);

  static const Color warning = Color(0xFFA16207);
  static const Color warningBackground = Color(0xFFFFF4D8);

  static const Color info = Color(0xFF087E98);
  static const Color infoBackground = Color(0xFFE0F5FA);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerBackground = Color(0xFFFEE2E2);

  static const Color neutral = Color(0xFF64748B);
  static const Color neutralBackground = Color(0xFFEDF1F5);

  // Autenticación.
  static const Color authSubmit = Color(0xFF00AACB);
  static const Color authSubmitBorder = Color(0xFF00A7C7);
  static const Color authFieldBorder = Color(0xFFD8E1EB);
  static const Color authLabel = Color(0xFF253752);
  static const Color authLink = Color(0xFF067CAA);

  static const Color calendarWeekday = Color(0xFFEAF0F9);

  static bool _isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color headingFor(BuildContext context) =>
      _isDark(context) ? Theme.of(context).colorScheme.onSurface : navy;

  static Color mutedFor(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  static Color surfaceFor(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color borderFor(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  static Color backgroundFor(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color successFor(BuildContext context) =>
      _isDark(context) ? darkSuccess : success;

  static Color successBackgroundFor(BuildContext context) =>
      _isDark(context) ? darkSuccessBackground : successBackground;

  static Color warningFor(BuildContext context) =>
      _isDark(context) ? darkWarning : warning;

  static Color warningBackgroundFor(BuildContext context) =>
      _isDark(context) ? darkWarningBackground : warningBackground;

  static Color infoFor(BuildContext context) =>
      _isDark(context) ? darkInfo : info;

  static Color infoBackgroundFor(BuildContext context) =>
      _isDark(context) ? darkInfoBackground : infoBackground;

  static Color neutralFor(BuildContext context) =>
      _isDark(context) ? darkNeutral : neutral;

  static Color neutralBackgroundFor(BuildContext context) =>
      _isDark(context) ? darkNeutralBackground : neutralBackground;

  static Color dangerFor(BuildContext context) =>
      _isDark(context) ? darkDanger : danger;

  static Color dangerBackgroundFor(BuildContext context) =>
      _isDark(context) ? darkDangerBackground : dangerBackground;

  static const darkSuccess = Color(0xFF86EFAC);
  static const darkSuccessBackground = Color(0xFF14532D);

  static const darkWarning = Color(0xFFFCD34D);
  static const darkWarningBackground = Color(0xFF422C12);

  static const darkInfo = Color(0xFFA5F3FC);
  static const darkInfoBackground = Color(0xFF164E63);

  static const darkDanger = Color(0xFFFCA5A5);
  static const darkDangerBackground = Color(0xFF450A0A);

  static const darkNeutral = Color(0xFFCBD5E1);
  static const darkNeutralBackground = Color(0xFF334155);
}
