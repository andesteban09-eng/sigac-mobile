import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/citas_paciente_controller.dart';

import '../../models/api_exception.dart';
import '../../models/cita.dart';
import '../../models/disponibilidad.dart';
import '../../models/horario_disponible.dart';

import '../../utils/date_formatter.dart';

import '../../widgets/sigac_calendar.dart';
import '../../widgets/sigac_available_slots_sheet.dart';
import '../../widgets/sigac_available_slot_card.dart';

class ReprogramarCitaView extends StatefulWidget {
  final Cita cita;
  final AuthController authController;
  final CitasPacienteController controller;

  const ReprogramarCitaView({
    super.key,
    required this.cita,
    required this.authController,
    required this.controller,
  });

  @override
  State<ReprogramarCitaView> createState() => _ReprogramarCitaViewState();
}

class _ReprogramarCitaViewState extends State<ReprogramarCitaView> {
  late DateTime _mes;
  late final String? _token;

  Disponibilidad? _disponibilidad;
  HorarioDisponible? _horario;

  bool _isLoading = false;
  String? _error;

  AuthController get _auth => widget.authController;

  bool get _sesionVigente =>
      _token != null &&
      _auth.accessToken == _token &&
      _auth.user?.rol == 'paciente';

  DateTime get _mesActual {
    final hoy = DateFormatter.hoyColombia();

    return DateTime(hoy.year, hoy.month);
  }

  @override
  void initState() {
    super.initState();

    _token = _auth.accessToken;
    _mes = _mesActual;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _cargar();
      }
    });
  }

  Future<void> _cargar() async {
    if (_isLoading || !_sesionVigente) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _disponibilidad = null;
      _horario = null;
    });

    final hoy = DateFormatter.hoyColombia();

    final primerDia = DateTime(_mes.year, _mes.month);

    final ultimoDia = DateTime(_mes.year, _mes.month + 1, 0);

    final desde = primerDia.isBefore(hoy) ? hoy : primerDia;

    try {
      final resultado = await widget.controller.consultarDisponibilidad(
        token: _token!,
        idcita: widget.cita.id,
        desde: DateFormatter.fechaIso(desde),
        hasta: DateFormatter.fechaIso(ultimoDia),
      );

      if (!mounted || !_sesionVigente) return;

      setState(() {
        _disponibilidad = resultado;
      });
    } on ApiException catch (e) {
      if (!mounted || !_sesionVigente) return;

      if (e.statusCode == 401) {
        await _auth.invalidarSesion(token: _token!);
        return;
      }

      setState(() {
        _error = e.message;
      });
    } catch (_) {
      if (!mounted || !_sesionVigente) return;

      setState(() {
        _error = 'No fue posible consultar los horarios.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _cambiarMes(int desplazamiento) async {
    if (_isLoading || !_sesionVigente) return;

    final nuevoMes = DateTime(_mes.year, _mes.month + desplazamiento);

    if (nuevoMes.isBefore(_mesActual)) return;

    setState(() {
      _mes = nuevoMes;
    });

    await _cargar();
  }

  Future<void> _seleccionarFecha(String fecha) async {
    final disponibilidad = _disponibilidad;

    if (_isLoading || !_sesionVigente || disponibilidad == null) {
      return;
    }

    final horarios = disponibilidad
        .horariosPorFecha(fecha)
        .where((item) => item.id != widget.cita.idHorario)
        .toList(growable: false);

    if (horarios.isEmpty) return;

    final seleccionado = await SigacAvailableSlotsSheet.show(
      context,
      fecha: fecha,
      horarios: horarios,
      idHorarioSeleccionado: _horario?.id,
    );

    if (!mounted ||
        !_sesionVigente ||
        seleccionado == null ||
        !identical(_disponibilidad, disponibilidad)) {
      return;
    }

    setState(() {
      _horario = seleccionado;
    });
  }

  Future<void> _confirmar() async {
    final horario = _horario;

    if (horario == null || _isLoading || !_sesionVigente) {
      return;
    }

    final confirmado = await showDialog<bool>(
      context: context,

      builder: (context) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,

          title: Text(
            'Confirmar reprogramación',
            style: TextStyle(
              color: AppColors.headingFor(context),
              fontWeight: FontWeight.w700,
            ),
          ),

          content: Text(
            'Tu cita será trasladada al '
            '${DateFormatter.fecha(horario.fechaHora)} '
            'a las ${DateFormatter.hora(horario.fechaHora)}.\n\n'
            'Esta acción consumirá una reprogramación.',
            style: TextStyle(color: colors.onSurface),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Volver'),
            ),

            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmado != true || !_sesionVigente) {
      return;
    }

    Navigator.of(context).pop(horario);
  }

  @override
  Widget build(BuildContext context) {
    final horario = _horario;

    final fechas =
        _disponibilidad?.horarios
            .where((item) => item.id != widget.cita.idHorario)
            .map((item) => item.fecha)
            .toSet() ??
        <String>{};

    return ListenableBuilder(
      listenable: _auth,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        if (!_sesionVigente) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('La sesión ya no está disponible.')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Reprogramar cita')),

          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  widget.cita.servicio?.nombre ?? 'Servicio médico',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(context),
                  ),
                ),

                const SizedBox(height: 12),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Horario actual',
                          style: TextStyle(
                            color: AppColors.headingFor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          DateFormatter.fecha(widget.cita.fechaCita),
                          style: TextStyle(color: colors.onSurface),
                        ),

                        Text(
                          DateFormatter.hora(widget.cita.fechaCita),
                          style: TextStyle(color: colors.onSurface),
                        ),

                        const Divider(),

                        Text(
                          'Reprogramaciones restantes: '
                          '${widget.cita.reprogramacionesRestantes}',
                          style: TextStyle(
                            color: AppColors.infoFor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Selecciona tu nuevo horario',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(context),
                  ),
                ),

                const SizedBox(height: 12),

                SigacCalendar(
                  mes: _mes,
                  fechasDisponibles: fechas,
                  fechaSeleccionada: horario?.fecha,
                  isLoading: _isLoading,
                  onMesAnterior: _mes.isAfter(_mesActual)
                      ? () => _cambiarMes(-1)
                      : null,
                  onMesSiguiente: () => _cambiarMes(1),
                  onFechaSeleccionada: _seleccionarFecha,
                ),

                const SizedBox(height: 20),

                if (_isLoading)
                  LinearProgressIndicator(color: colors.secondary)
                else if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: colors.error)),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _cargar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ] else if (fechas.isEmpty)
                  Text(
                    'No hay horarios disponibles durante '
                    'este mes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  )
                else if (horario != null) ...[
                  Text(
                    'Nuevo horario seleccionado',
                    style: TextStyle(
                      color: AppColors.headingFor(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    DateFormatter.fecha(horario.fechaHora),
                    style: TextStyle(color: colors.onSurface),
                  ),

                  const SizedBox(height: 8),

                  SigacAvailableSlotCard(
                    horario: horario,
                    seleccionado: true,
                    onTap: () => _seleccionarFecha(horario.fecha),
                  ),
                ],
              ],
            ),
          ),

          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FilledButton.icon(
                onPressed: horario == null || _isLoading || _error != null
                    ? null
                    : _confirmar,
                icon: const Icon(Icons.event_available),
                label: const Text('Confirmar nuevo horario'),
              ),
            ),
          ),
        );
      },
    );
  }
}
