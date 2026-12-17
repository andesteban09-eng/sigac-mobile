import 'package:calendar_view/calendar_view.dart';

// calendar_view 2.0.0 requiere los widgets Material
// originales de Flutter para su integración.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as mui;

import '../config/appointment_status_style.dart';
import '../config/app_colors.dart';
import '../config/calendar_theme.dart' as sigac_theme;
import '../models/cita_profesional.dart';
import '../utils/date_formatter.dart';

enum ProfessionalCalendarMode { month, week, day }

class SigacProfessionalCalendar extends StatefulWidget {
  final List<CitaProfesional> citas;
  final DateTime fecha;
  final ProfessionalCalendarMode mode;

  final ValueChanged<DateTime> onPageChanged;
  final ValueChanged<List<CitaProfesional>> onCitasSelected;

  const SigacProfessionalCalendar({
    super.key,
    required this.citas,
    required this.fecha,
    required this.mode,
    required this.onPageChanged,
    required this.onCitasSelected,
  });

  @override
  State<SigacProfessionalCalendar> createState() =>
      _SigacProfessionalCalendarState();
}

class _SigacProfessionalCalendarState extends State<SigacProfessionalCalendar> {
  late final EventController<Object?> _eventController;

  // Límites de navegación.
  // Evitan problemas de precisión en el PageView del calendario.
  static final DateTime _minCalendarDate = DateTime(2020, 1, 1);
  static final DateTime _maxCalendarDate = DateTime(2035, 12, 31);

  // Estilo compartido por los encabezados.
  HeaderStyle get _headerStyle {
    return const HeaderStyle.withSameIcons(
      decoration: BoxDecoration(color: AppColors.navy),
      headerTextStyle: TextStyle(
        color: AppColors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      iconConfig: IconDataConfig(
        color: AppColors.white,
        size: 24,
        padding: EdgeInsets.all(10),
      ),
    );
  }

  // Estilo compartido por las líneas horizontales.
  HourIndicatorSettings get _hourIndicatorStyle {
    return HourIndicatorSettings(
      color: _colors.outlineVariant,
      height: 1.0,
      lineStyle: LineStyle.solid,
    );
  }

  // Tema Material nativo localizado.
  // Las extensiones de calendar_view se encuentran centralizadas
  // en config/calendar_theme.dart.

  ColorScheme get _colors {
    final colors = mui.Theme.of(context).colorScheme;

    return ColorScheme(
      brightness: colors.brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.onSecondaryContainer,
      error: colors.error,
      onError: colors.onError,
      surface: colors.surface,
      onSurface: colors.onSurface,
      onSurfaceVariant: colors.onSurfaceVariant,
      surfaceContainer: colors.surfaceContainer,
      surfaceContainerHighest: colors.surfaceContainerHighest,
      outline: colors.outline,
      outlineVariant: colors.outlineVariant,
    );
  }

  ThemeData get _calendarTheme {
    final colors = _colors;

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      extensions: sigac_theme.CalendarTheme.extensions(colors),
    );
  }

  @override
  void initState() {
    super.initState();

    _eventController = EventController<Object?>();

    _sincronizarEventos();
  }

  @override
  void didUpdateWidget(covariant SigacProfessionalCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.citas, widget.citas)) {
      _sincronizarEventos();
    }
  }

  // ---------------------------------------------------------
  // Gestión de eventos
  // ---------------------------------------------------------

  void _sincronizarEventos() {
    _eventController.clear();

    _eventController.addAll(widget.citas.map(_crearEvento).toList());
  }

  CalendarEventData<Object?> _crearEvento(CitaProfesional cita) {
    final colombia = cita.fechaCita.toUtc().subtract(const Duration(hours: 5));

    final inicio = DateTime(
      colombia.year,
      colombia.month,
      colombia.day,
      colombia.hour,
      colombia.minute,
      colombia.second,
    );

    // Duración exclusivamente visual.
    final fin = inicio.add(const Duration(minutes: 30));

    return CalendarEventData<Object?>(
      date: DateTime(inicio.year, inicio.month, inicio.day),
      startTime: inicio,
      endTime: fin,
      title: cita.paciente?.nombre ?? 'Paciente',
      description: cita.servicio?.nombre ?? 'Cita médica',
      color: _colorEstado(cita.estado),
      event: cita,
    );
  }

  Color _colorEstado(String estado) {
    final (foreground, _) = AppointmentStatusStyle.colores(estado);

    return foreground;
  }

  void _seleccionarEventos(List<CalendarEventData<Object?>> eventos) {
    final citas = eventos
        .map((evento) => evento.event)
        .whereType<CitaProfesional>()
        .toList();

    if (citas.isNotEmpty) {
      widget.onCitasSelected(citas);
    }
  }

  // ---------------------------------------------------------
  // Formato de fechas y horas
  // ---------------------------------------------------------

  String _tituloMes(DateTime date, {DateTime? secondaryDate}) {
    return '${DateFormatter.nombreMes(date)} ${date.year}';
  }

  String _tituloDia(DateTime date, {DateTime? secondaryDate}) {
    return DateFormatter.fechaCalendario(date);
  }

  String _tituloSemana(DateTime date, {DateTime? secondaryDate}) {
    final inicio = date.subtract(
      Duration(days: date.weekday - DateTime.monday),
    );

    final fin = secondaryDate ?? inicio.add(const Duration(days: 6));

    return '${inicio.day}/${inicio.month} - '
        '${fin.day}/${fin.month}/${fin.year}';
  }

  String _nombreDia(int day) {
    const dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

    return dias[day % 7];
  }

  String _horaCalendario(DateTime date, {DateTime? secondaryDate}) {
    final hora = date.hour.toString().padLeft(2, '0');
    final minuto = date.minute.toString().padLeft(2, '0');

    return '$hora:$minuto';
  }

  // ---------------------------------------------------------
  // Vista mensual
  // ---------------------------------------------------------

  Widget _monthView() {
    return MonthView<Object?>(
      key: const ValueKey('sigac-calendar-month'),
      controller: _eventController,

      monthViewStyle: MonthViewStyle(
        minMonth: _minCalendarDate,
        maxMonth: _maxCalendarDate,
        initialMonth: widget.fecha,
        startDay: WeekDays.monday,
        borderColor: _colors.outlineVariant,
        useAvailableVerticalSpace: true,
        hideDaysNotInMonth: false,
        headerStyle: _headerStyle,
      ),

      monthViewThemeSettings: MonthViewThemeSettings(
        headerStyle: _headerStyle,
        weekDayBorderColor: _colors.outlineVariant,
        weekDayBackgroundColor: _colors.surfaceContainerHighest,

        weekDayTextStyle: TextStyle(
          color: _colors.onSurface,
          fontWeight: FontWeight.w600,
        ),

        cellsInMonthHighlightColor: _colors.secondaryContainer,
        cellsInMonthHighlightedTitleColor: _colors.onSecondaryContainer,
        cellsNotInMonthHighlightedTitleColor: _colors.onSurfaceVariant,
      ),

      monthViewBuilders: MonthViewBuilders<Object?>(
        headerStringBuilder: _tituloMes,
        weekDayStringBuilder: _nombreDia,

        onPageChange: (date, page) {
          widget.onPageChanged(date);
        },

        onCellTap: (events, date) {
          _seleccionarEventos(events);
        },

        onEventTap: (event, date) {
          _seleccionarEventos([event]);
        },
      ),
    );
  }

  // ---------------------------------------------------------
  // Vista semanal
  // ---------------------------------------------------------

  Widget _weekView() {
    return WeekView<Object?>(
      key: const ValueKey('sigac-calendar-week'),
      controller: _eventController,

      initialDay: widget.fecha,
      startDay: WeekDays.monday,
      minDay: _minCalendarDate,
      maxDay: _maxCalendarDate,

      backgroundColor: _colors.surface,
      weekTitleBackgroundColor: _colors.surfaceContainerHighest,
      headerStyle: _headerStyle,

      heightPerMinute: 1.4,
      keepScrollOffset: true,
      timeLineWidth: 48,

      startHour: 0,
      endHour: 24,
      showHalfHours: true,

      hourIndicatorSettings: _hourIndicatorStyle,
      halfHourIndicatorSettings: _hourIndicatorStyle,

      headerStringBuilder: _tituloSemana,
      weekDayStringBuilder: _nombreDia,
      timeLineStringBuilder: _horaCalendario,

      onPageChange: (date, page) {
        widget.onPageChanged(date);
      },

      onEventTap: (events, date) {
        _seleccionarEventos(events);
      },
    );
  }

  // ---------------------------------------------------------
  // Vista diaria
  // ---------------------------------------------------------

  Widget _dayView(double width) {
    return DayView<Object?>(
      key: const ValueKey('sigac-calendar-day'),
      controller: _eventController,

      initialDay: widget.fecha,
      minDay: _minCalendarDate,
      maxDay: _maxCalendarDate,

      backgroundColor: _colors.surface,
      headerStyle: _headerStyle,

      heightPerMinute: 1.0,
      keepScrollOffset: false,
      timeLineWidth: 48,

      startHour: 0,
      endHour: 24,
      showHalfHours: true,

      // Utiliza el ancho real disponible en el contenedor,
      // en lugar del ancho total de la pantalla.
      width: width,

      hourIndicatorSettings: _hourIndicatorStyle,
      halfHourIndicatorSettings: _hourIndicatorStyle,

      dateStringBuilder: _tituloDia,
      timeStringBuilder: _horaCalendario,

      onPageChange: (date, page) {
        widget.onPageChanged(date);
      },

      onEventTap: (events, date) {
        _seleccionarEventos(events);
      },
    );
  }

  // ---------------------------------------------------------
  // Construcción del calendario
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Ancho compartido por el contenedor y la vista diaria.
        final width = constraints.maxWidth.floorToDouble();

        return Center(
          child: SizedBox(
            width: width,

            child: Theme(
              data: _calendarTheme,

              child: Material(
                color: _colors.surface,

                child: ClipRect(
                  child: switch (widget.mode) {
                    ProfessionalCalendarMode.month => _monthView(),
                    ProfessionalCalendarMode.week => _weekView(),
                    ProfessionalCalendarMode.day => _dayView(width),
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _eventController.dispose();

    super.dispose();
  }
}
