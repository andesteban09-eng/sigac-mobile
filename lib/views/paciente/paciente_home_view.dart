import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/paciente_dashboard_controller.dart';
import '../../controllers/citas_paciente_controller.dart';
import '../../controllers/notification_controller.dart';

import '../../widgets/sigac_notification_bell.dart';
import '../../widgets/sigac_metric_card.dart';
import '../../widgets/sigac_appointment_card.dart';
import '../../widgets/sigac_complete_profile_dialog.dart';
import '../../widgets/sigac_patient_appointment_actions.dart';

class PacienteHomeView extends StatefulWidget {
  final AuthController controller;

  final PacienteDashboardController dashboardController;

  final CitasPacienteController citasController;

  final NotificationController notificationController;

  final Future<void> Function() onAppointmentsChanged;

  const PacienteHomeView({
    super.key,
    required this.controller,
    required this.dashboardController,
    required this.citasController,
    required this.onAppointmentsChanged,
    required this.notificationController,
  });

  @override
  State<PacienteHomeView> createState() => _PacienteHomeViewState();
}

class _PacienteHomeViewState extends State<PacienteHomeView> {
  PacienteDashboardController get _dashboard => widget.dashboardController;

  AuthController get _auth => widget.controller;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cargar());
      }
    });
  }

  Future<void> _cargar() async {
    final token = _auth.accessToken;

    if (token == null || _auth.user?.rol != 'paciente') {
      return;
    }

    await _dashboard.cargar(token: token);

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_dashboard.statusCode == 401) {
      await _auth.invalidarSesion(token: token);

      return;
    }

    if (_dashboard.error != null) {
      return;
    }

    await _solicitarCompletarPerfil(token);
  }

  Future<void> _solicitarCompletarPerfil(String token) async {
    if (!mounted ||
        _auth.accessToken != token ||
        _dashboard.dashboard?.perfilCompleto != false) {
      return;
    }

    final router = GoRouter.of(context);

    if (router.routeInformationProvider.value.uri.path !=
        AppRoutes.pacienteHome) {
      return;
    }

    if (!_auth.consumirSolicitudCompletarPerfil(token: token)) {
      return;
    }

    final completar = await SigacCompleteProfileDialog.show(context);

    if (!mounted || _auth.accessToken != token || !completar) {
      return;
    }

    context.go(AppRoutes.pacientePerfil);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _dashboard]),
      builder: (context, child) {
        if (!_auth.isAuthenticated || _auth.user?.rol != 'paciente') {
          return const SizedBox.shrink();
        }

        final datos = _dashboard.dashboard;

        return Scaffold(
          appBar: AppBar(
            title: const Text('SIGAC'),
            actions: [
              SigacNotificationBell(controller: widget.notificationController),
            ],
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _cargar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Hola, ${_auth.user?.name ?? ''}',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingFor(context),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Gestiona tu atención médica.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (_dashboard.isLoading)
                    LinearProgressIndicator(color: colors.secondary),

                  if (_dashboard.error != null) ...[
                    const SizedBox(height: 12),
                    _errorCard(),
                  ],

                  if (datos != null) ...[
                    if (!datos.perfilCompleto) ...[
                      _perfilIncompleto(),
                      const SizedBox(height: 16),
                    ],

                    SigacMetricCard(
                      label: 'Citas pendientes',
                      value: datos.citasPendientes.toString(),
                      icon: Icons.pending_actions_outlined,
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Próxima cita',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.headingFor(context),
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (datos.proximaCita != null)
                      SigacAppointmentCard.paciente(
                        cita: datos.proximaCita!,
                        action: SigacPatientAppointmentActions(
                          key: ValueKey(datos.proximaCita!.id),
                          cita: datos.proximaCita!,
                          authController: _auth,
                          controller: widget.citasController,
                          onChanged: widget.onAppointmentsChanged,
                        ),
                      )
                    else
                      _sinCitas(),

                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: () {
                        context.go(AppRoutes.pacienteAgendar);
                      },

                      icon: const Icon(Icons.calendar_month),

                      label: const Text('Agendar una cita'),
                    ),
                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () {
                        context.go(AppRoutes.pacienteCitas);
                      },
                      icon: const Icon(Icons.event_available),
                      label: const Text('Consultar mis citas'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _errorCard() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, size: 36, color: colors.error),

            const SizedBox(height: 12),

            Text(
              _dashboard.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _dashboard.isLoading ? null : _cargar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sinCitas() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 48,
              color: colors.secondary,
            ),

            const SizedBox(height: 12),

            Text(
              'No tienes citas pendientes',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.headingFor(context),
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Tus próximas citas aparecerán aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _perfilIncompleto() {
    final warning = AppColors.warningFor(context);
    final background = AppColors.warningBackgroundFor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_outlined, color: warning),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Tu perfil está incompleto.',
                  style: TextStyle(color: warning, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Completa tu información personal '
            'para poder agendar citas médicas.',
            style: TextStyle(color: warning),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              context.go(AppRoutes.pacientePerfil);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: warning,
              side: BorderSide(color: warning),
            ),
            icon: const Icon(Icons.person_outline),
            label: const Text('Completar perfil'),
          ),
        ],
      ),
    );
  }
}
