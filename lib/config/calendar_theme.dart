import 'package:calendar_view/calendar_view.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;

import 'app_colors.dart';

class CalendarTheme {
  CalendarTheme._();

  static MonthViewThemeData month(legacy.ColorScheme colors) {
    return MonthViewThemeData(
      cellInMonthColor: colors.surface,
      cellNotInMonthColor: colors.surfaceContainer,
      cellTextColor: colors.onSurface,
      cellBorderColor: colors.outlineVariant,

      weekDayTileColor: colors.surfaceContainerHighest,
      weekDayTextColor: colors.onSurface,
      weekDayBorderColor: colors.outlineVariant,

      headerIconColor: AppColors.white,
      headerTextColor: AppColors.white,
      headerBackgroundColor: AppColors.navy,

      cellHighlightColor: colors.secondary,
    );
  }

  static WeekViewThemeData week(legacy.ColorScheme colors) {
    return WeekViewThemeData(
      weekDayTileColor: colors.surfaceContainerHighest,
      weekDayTextColor: colors.onSurface,

      hourLineColor: colors.outlineVariant,
      halfHourLineColor: colors.outlineVariant,
      quarterHourLineColor: colors.outlineVariant,

      liveIndicatorColor: colors.secondary,

      pageBackgroundColor: colors.surface,

      headerIconColor: AppColors.white,
      headerTextColor: AppColors.white,
      headerBackgroundColor: AppColors.navy,

      timelineTextColor: colors.onSurfaceVariant,

      borderColor: colors.outlineVariant,
      verticalLinesColor: colors.outlineVariant,
    );
  }

  static DayViewThemeData day(legacy.ColorScheme colors) {
    return DayViewThemeData(
      hourLineColor: colors.outlineVariant,
      halfHourLineColor: colors.outlineVariant,
      quarterHourLineColor: colors.outlineVariant,

      pageBackgroundColor: colors.surface,
      liveIndicatorColor: colors.secondary,

      headerIconColor: AppColors.white,
      headerTextColor: AppColors.white,
      headerBackgroundColor: AppColors.navy,

      timelineTextColor: colors.onSurfaceVariant,
    );
  }

  static List<legacy.ThemeExtension<dynamic>> extensions(
    legacy.ColorScheme colors,
  ) {
    return [month(colors), week(colors), day(colors)];
  }
}
