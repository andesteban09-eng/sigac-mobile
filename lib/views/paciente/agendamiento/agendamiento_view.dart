import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/agendamiento_controller.dart';

import '../../../widgets/sigac_booking_progress.dart';

import 'tipo_servicio_view.dart';
import 'servicio_view.dart';
import 'disponibilidad_view.dart';
import 'confirmacion_view.dart';

import 'package:go_router/go_router.dart';

import '../../../config/app_routes.dart';
import '../../../controllers/paciente_dashboard_controller.dart';
import 'cita_exitosa_view.dart';

class AgendamientoView extends StatefulWidget {
  final AuthController authController;

  final AgendamientoController controller;

  final PacienteDashboardController dashboardController;

  const AgendamientoView({
    super.key,
    required this.authController,
    required this.controller,
    required this.dashboardController,
  });

  @override
  State<AgendamientoView> createState() => _AgendamientoViewState();
}

class _AgendamientoViewState extends State<AgendamientoView> {
  AuthController get _auth => widget.authController;

  AgendamientoController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cargarPaso());
      }
    });
  }

  Future<void> _cargarPaso() async {
    final token = _auth.accessToken;

    if (token == null || _auth.user?.rol != 'paciente') {
      return;
    }

    switch (_controller.paso) {
      case 0:
        await _controller.cargarTipos(token: token);
        break;

      case 1:
        await _controller.cargarServicios(token: token);
        break;

      case 2:
        await _controller.cargarMes(token: token);
        break;
    }

    await _verificarAcceso(token);
  }

  Future<void> _siguiente() async {
    if (!_controller.puedeContinuar) return;

    if (_controller.paso == 3) {
      await _confirmar();

      return;
    }

    _controller.limpiarMensajeRegistro();

    _controller.siguiente();

    await _cargarPaso();
  }

  Future<void> _confirmar() async {
    final token = _auth.accessToken;

    if (token == null ||
        _auth.user?.rol != 'paciente' ||
        !_controller.puedeConfirmar) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _controller.confirmar(token: token);

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    await _verificarAcceso(token);

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_controller.agendamientoExitoso) {
      widget.dashboardController.limpiar();

      await widget.dashboardController.cargar(token: token);

      if (!mounted || _auth.accessToken != token) {
        return;
      }

      if (widget.dashboardController.statusCode == 401) {
        await _auth.invalidarSesion(token: token);
      }

      return;
    }

    if (_controller.errorCode == 'SCHEDULE_UNAVAILABLE') {
      await _controller.cargarMes(token: token);

      await _verificarAcceso(token);
    }
  }

  void _volverInicio() {
    if (!_auth.isAuthenticated || _auth.user?.rol != 'paciente') {
      return;
    }

    context.go(AppRoutes.pacienteHome);
  }

  Future<void> _agendarOtra() async {
    if (!_controller.agendamientoExitoso ||
        !_auth.isAuthenticated ||
        _auth.user?.rol != 'paciente') {
      return;
    }

    _controller.limpiar();

    await _cargarPaso();
  }

  Widget _contenido() {
    final colors = Theme.of(context).colorScheme;
    if (_controller.isSubmitting) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.primary),

            const SizedBox(height: 20),

            Text(
              'Registrando tu cita...',
              style: TextStyle(
                color: AppColors.headingFor(context),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Espera un momento, por favor.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    if (_controller.error != null) {
      return _errorView();
    }

    if (_controller.isLoading && _controller.paso != 2) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    return switch (_controller.paso) {
      0 => TipoServicioView(controller: _controller),

      1 => ServicioView(controller: _controller),

      2 => DisponibilidadView(
        controller: _controller,

        onMesAnterior: () {
          unawaited(_cambiarMes(-1));
        },

        onMesSiguiente: () {
          unawaited(_cambiarMes(1));
        },
      ),

      3 => ConfirmacionView(controller: _controller),

      _ => const SizedBox.shrink(),
    };
  }

  Widget _errorView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(
              Icons.info_outline,
              size: 48,
              color: AppColors.warningFor(context),
            ),

            const SizedBox(height: 16),

            Text(_controller.error!, textAlign: TextAlign.center),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: _cargarPaso,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mensajeRegistroView() {
    final mensaje = _controller.mensajeRegistro;

    if (mensaje == null) {
      return const SizedBox.shrink();
    }

    final warning = AppColors.warningFor(context);
    final background = AppColors.warningBackgroundFor(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: warning, size: 22),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              mensaje,
              style: TextStyle(color: warning, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _controller]),

      builder: (context, child) {
        if (!_auth.isAuthenticated || _auth.user?.rol != 'paciente') {
          return const SizedBox.shrink();
        }

        final cita = _controller.citaRegistrada;

        if (cita != null) {
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                _retroceder();
              }
            },
            child: Scaffold(
              appBar: AppBar(title: const Text('Agendar cita')),
              body: SafeArea(
                child: CitaExitosaView(
                  cita: cita,
                  onVolverInicio: _volverInicio,
                  onAgendarOtra: () {
                    unawaited(_agendarOtra());
                  },
                ),
              ),
            ),
          );
        }
        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            _retroceder();
          },

          child: Scaffold(
            appBar: AppBar(title: const Text('Agendar cita')),

            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),

                    child: SigacBookingProgress(paso: _controller.paso),
                  ),

                  _mensajeRegistroView(),

                  Expanded(child: _contenido()),

                  Container(
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border(
                        top: BorderSide(color: colors.outlineVariant),
                      ),
                    ),

                    child: _controller.resultadoIncierto
                        ? SizedBox(
                            width: double.infinity,

                            child: OutlinedButton.icon(
                              onPressed: _volverInicio,

                              icon: const Icon(Icons.home_outlined),

                              label: const Text('Volver al inicio'),
                            ),
                          )
                        : Row(
                            children: [
                              if (_controller.paso > 0) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _controller.isLoading
                                        ? null
                                        : _retroceder,

                                    child: const Text('Anterior'),
                                  ),
                                ),

                                const SizedBox(width: 12),
                              ],

                              Expanded(
                                child: FilledButton(
                                  onPressed: _controller.puedeContinuar
                                      ? _siguiente
                                      : null,

                                  child: _controller.isSubmitting
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colors.primary,
                                          ),
                                        )
                                      : Text(
                                          _controller.paso == 3
                                              ? 'Confirmar'
                                              : 'Continuar',
                                        ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _cambiarMes(int desplazamiento) async {
    final token = _auth.accessToken;

    if (token == null || _auth.user?.rol != 'paciente') {
      return;
    }

    await _controller.cambiarMes(token: token, desplazamiento: desplazamiento);

    await _verificarAcceso(token);
  }

  Future<void> _verificarAcceso(String token) async {
    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_controller.statusCode == 401) {
      await _auth.invalidarSesion(token: token);

      return;
    }

    if (_controller.errorCode == 'PATIENT_PROFILE_INCOMPLETE') {
      final router = GoRouter.of(context);

      // No interrumpir otra pantalla si el usuario
      // cambió de pestaña durante la solicitud.
      final location = router.routeInformationProvider.value.uri.path;

      if (location != AppRoutes.pacienteAgendar) {
        return;
      }

      _controller.limpiar();

      context.go(AppRoutes.pacientePerfil);

      widget.dashboardController.limpiar();

      await widget.dashboardController.cargar(token: token);

      if (!mounted || _auth.accessToken != token) {
        return;
      }

      if (widget.dashboardController.statusCode == 401) {
        await _auth.invalidarSesion(token: token);
      }
    }
  }

  void _retroceder() {
    if (!_auth.isAuthenticated ||
        _auth.user?.rol != 'paciente' ||
        _controller.isSubmitting) {
      return;
    }

    if (_controller.agendamientoExitoso || _controller.resultadoIncierto) {
      _volverInicio();

      return;
    }

    if (_controller.isLoading) {
      return;
    }

    if (_controller.paso > 0) {
      _controller.anterior();

      return;
    }

    _volverInicio();
  }
}
