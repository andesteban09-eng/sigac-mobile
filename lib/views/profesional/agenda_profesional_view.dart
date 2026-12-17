import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';
import '../../controllers/agenda_profesional_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/citas_profesional_controller.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/sigac_appointment_detail_sheet.dart';
import '../../widgets/sigac_professional_calendar.dart';

class AgendaProfesionalView extends StatefulWidget {
  final AuthController authController;
  final AgendaProfesionalController controller;
  final CitasProfesionalController citasController;

  final Future<void> Function() onAppointmentsChanged;

  const AgendaProfesionalView({
    super.key,
    required this.authController,
    required this.controller,
    required this.citasController,
    required this.onAppointmentsChanged,
  });

  @override
  State<AgendaProfesionalView> createState() => _AgendaProfesionalViewState();
}

class _AgendaProfesionalViewState extends State<AgendaProfesionalView> {
  late DateTime _fecha;

  ProfessionalCalendarMode _mode = ProfessionalCalendarMode.month;

  AuthController get _auth => widget.authController;

  AgendaProfesionalController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();

    _fecha = DateFormatter.hoyColombia();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargar();
      }
    });
  }

  ({DateTime desde, DateTime hasta}) _rangoVisible() {
    final fecha = DateTime(_fecha.year, _fecha.month, _fecha.day);

    switch (_mode) {
      case ProfessionalCalendarMode.month:
        final primerDia = DateTime(fecha.year, fecha.month, 1);

        final desde = primerDia.subtract(
          Duration(days: primerDia.weekday - DateTime.monday),
        );

        final hasta = desde.add(const Duration(days: 41));

        return (desde: desde, hasta: hasta);

      case ProfessionalCalendarMode.week:
        final desde = fecha.subtract(
          Duration(days: fecha.weekday - DateTime.monday),
        );

        return (desde: desde, hasta: desde.add(const Duration(days: 6)));

      case ProfessionalCalendarMode.day:
        return (desde: fecha, hasta: fecha);
    }
  }

  Future<void> _cargar() async {
    final token = _auth.accessToken;

    if (token == null || _auth.user?.rol.toLowerCase() != 'profesional') {
      return;
    }

    final rango = _rangoVisible();

    await _controller.cargar(
      token: token,
      desde: DateFormatter.fechaIso(rango.desde),
      hasta: DateFormatter.fechaIso(rango.hasta),
    );

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_controller.statusCode == 401) {
      await _auth.invalidarSesion(token: token);
    }
  }

  void _cambiarModo(ProfessionalCalendarMode mode) {
    if (_mode == mode) return;

    setState(() {
      _mode = mode;
    });

    _cargar();
  }

  void _cambiarPagina(DateTime fecha) {
    if (!mounted) return;

    final anterior = _rangoVisible();

    setState(() {
      _fecha = fecha;
    });

    final nuevo = _rangoVisible();

    if (anterior.desde == nuevo.desde && anterior.hasta == nuevo.hasta) {
      return;
    }

    _cargar();
  }

  // ---------------------------------------------------------
  // Selector de vista
  // ---------------------------------------------------------

  Widget _selectorVista() {
    return Padding(
      padding: const EdgeInsets.all(12),

      child: SegmentedButton<ProfessionalCalendarMode>(
        segments: const [
          ButtonSegment(
            value: ProfessionalCalendarMode.month,
            label: Text('Mes'),
            icon: Icon(Icons.calendar_month),
          ),

          ButtonSegment(
            value: ProfessionalCalendarMode.week,
            label: Text('Semana'),
            icon: Icon(Icons.view_week_outlined),
          ),

          ButtonSegment(
            value: ProfessionalCalendarMode.day,
            label: Text('Día'),
            icon: Icon(Icons.today_outlined),
          ),
        ],

        selected: {_mode},

        onSelectionChanged: (selection) {
          _cambiarModo(selection.first);
        },

        showSelectedIcon: false,
      ),
    );
  }

  // ---------------------------------------------------------
  // Leyenda de estados
  // ---------------------------------------------------------

  Widget _estado(String label, Color color) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          width: 9,
          height: 9,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 5),

        Text(
          label,

          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _leyenda() {
    return Padding(
      padding: const EdgeInsets.all(12),

      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,

        // Estos colores son intencionalmente estáticos.
        // Deben coincidir con los eventos del calendario
        // profesional en ambos temas.
        children: [
          _estado('Pendiente', AppColors.warning),
          _estado('Confirmada', AppColors.info),
          _estado('Realizada', AppColors.success),
          _estado('Cancelada', AppColors.danger),
          _estado('No asistió', AppColors.neutral),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // Estado de error
  // ---------------------------------------------------------

  Widget _errorView(String message) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(12),

      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              Icon(Icons.cloud_off_outlined, color: colors.error, size: 32),

              const SizedBox(height: 8),

              Text(
                message,
                textAlign: TextAlign.center,

                style: TextStyle(color: colors.onSurface),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _cargar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // Construcción de la vista
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _controller]),

      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        if (!_auth.isAuthenticated ||
            _auth.user?.rol.toLowerCase() != 'profesional') {
          return const SizedBox.shrink();
        }

        final agenda = _controller.agenda;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi agenda'),

            actions: [
              IconButton(
                tooltip: 'Actualizar agenda',

                onPressed: _controller.isLoading ? null : _cargar,

                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          body: SafeArea(
            child: Column(
              children: [
                _selectorVista(),

                if (_controller.isLoading)
                  LinearProgressIndicator(color: colors.secondary),

                if (_controller.error != null) _errorView(_controller.error!),

                if (agenda != null && !agenda.perfilActivo)
                  Padding(
                    padding: const EdgeInsets.all(12),

                    child: Text(
                      'Tu perfil profesional no está activo.',

                      style: TextStyle(color: AppColors.warningFor(context)),
                    ),
                  ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),

                    child: SigacProfessionalCalendar(
                      citas: _controller.citas,
                      fecha: _fecha,
                      mode: _mode,

                      onPageChanged: _cambiarPagina,

                      onCitasSelected: (citas) {
                        SigacAppointmentDetailSheet.show(
                          context,
                          citas: citas,
                          authController: _auth,
                          citasController: widget.citasController,
                          onAppointmentsChanged: widget.onAppointmentsChanged,
                        );
                      },
                    ),
                  ),
                ),

                _leyenda(),

                Padding(
                  padding: const EdgeInsets.only(bottom: 8),

                  child: Text(
                    'Hora de Colombia · Bloques ilustrativos',

                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
