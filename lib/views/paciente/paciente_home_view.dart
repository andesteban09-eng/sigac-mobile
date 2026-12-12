import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/paciente_dashboard_controller.dart';

import '../../widgets/sigac_metric_card.dart';
import '../../widgets/sigac_appointment_card.dart';

class PacienteHomeView extends StatefulWidget {
  final AuthController controller;

  final PacienteDashboardController dashboardController;

  const PacienteHomeView({
    super.key,
    required this.controller,
    required this.dashboardController,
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _dashboard]),
      builder: (context, child) {
        if (!_auth.isAuthenticated || _auth.user?.rol != 'paciente') {
          return const SizedBox.shrink();
        }

        final datos = _dashboard.dashboard;

        return Scaffold(
          appBar: AppBar(title: const Text('SIGAC')),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _cargar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Hola, ${_auth.user?.name ?? ''}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Gestiona tu atención médica.',
                    style: TextStyle(color: AppColors.muted, fontSize: 15),
                  ),

                  const SizedBox(height: 24),

                  if (_dashboard.isLoading)
                    const LinearProgressIndicator(color: AppColors.aqua),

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

                    const Text(
                      'Próxima cita',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (datos.proximaCita != null)
                      SigacAppointmentCard(cita: datos.proximaCita!)
                    else
                      _sinCitas(),

                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: datos.perfilCompleto
                          ? () {
                              context.go(AppRoutes.pacienteAgendar);
                            }
                          : null,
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 36,
              color: AppColors.danger,
            ),

            const SizedBox(height: 12),

            Text(
              _dashboard.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.event_available_outlined,
              size: 48,
              color: AppColors.aqua,
            ),

            const SizedBox(height: 12),

            const Text(
              'No tienes citas pendientes',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tus próximas citas aparecerán aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _perfilIncompleto() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warningBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_outlined, color: AppColors.warning),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Completa tu perfil antes de agendar una cita.',
              style: TextStyle(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
