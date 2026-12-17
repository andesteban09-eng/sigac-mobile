import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(
    const ColorScheme.light(
      primary: AppColors.navy,
      onPrimary: AppColors.white,

      primaryContainer: AppColors.calendarWeekday,
      onPrimaryContainer: AppColors.navy,

      secondary: AppColors.aqua,
      onSecondary: AppColors.navy,

      secondaryContainer: AppColors.infoBackground,
      onSecondaryContainer: AppColors.info,

      surface: AppColors.white,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.muted,

      surfaceContainer: AppColors.background,
      surfaceContainerHighest: AppColors.surface,

      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: AppColors.dangerBackground,
      onErrorContainer: AppColors.danger,

      outline: AppColors.authFieldBorder,
      outlineVariant: AppColors.border,
    ),
    scaffoldBackground: AppColors.background,
  );

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: AppColors.aquaLight,
      onPrimary: AppColors.navy,

      primaryContainer: AppColors.darkInfoBackground,
      onPrimaryContainer: Color(0xFFCFFAFE),

      secondary: AppColors.aqua,
      onSecondary: Color(0xFF062A35),

      secondaryContainer: Color(0xFF1E3A4C),
      onSecondaryContainer: Color(0xFFBAE6FD),

      surface: Color(0xFF1E293B),
      onSurface: Color(0xFFE2E8F0),
      onSurfaceVariant: Color(0xFF94A3B8),

      surfaceContainer: Color(0xFF172033),
      surfaceContainerHighest: Color(0xFF334155),

      error: AppColors.darkDanger,
      onError: AppColors.darkDangerBackground,
      errorContainer: AppColors.darkDangerBackground,
      onErrorContainer: Color(0xFFFECACA),

      outline: AppColors.neutral,
      outlineVariant: AppColors.darkNeutralBackground,
    ),
    scaffoldBackground: const Color(0xFF0F172A),
  );

  static ThemeData _build(
    ColorScheme colors, {
    required Color scaffoldBackground,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,

      scaffoldBackgroundColor: scaffoldBackground,

      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),

        labelStyle: TextStyle(color: colors.onSurface),

        hintStyle: TextStyle(color: colors.onSurfaceVariant),

        border: _inputBorder(colors.outlineVariant),

        enabledBorder: _inputBorder(colors.outline),

        focusedBorder: _inputBorder(colors.primary, width: 2),

        errorBorder: _inputBorder(colors.error),

        focusedErrorBorder: _inputBorder(colors.error, width: 2),
      ),

      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.secondary,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
