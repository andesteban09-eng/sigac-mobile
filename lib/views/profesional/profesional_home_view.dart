import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';

import '../../models/cita_profesional.dart';
import '../../models/profesional_dashboard.dart';

import '../../widgets/sigac_notification_bell.dart';
import '../../widgets/sigac_metric_card.dart';
import '../../widgets/sigac_appointment_card.dart';
import '../../widgets/sigac_complete_appointment_action.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/profesional_dashboard_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/citas_profesional_controller.dart';

class ProfesionalHomeView extends StatefulWidget {
  final AuthController controller;

  final ProfesionalDashboardController dashboardController;
  final CitasProfesionalController citasController;

  final NotificationController notificationController;

  final Future<void> Function() onAppointmentsChanged;

  const ProfesionalHomeView({
    super.key,
    required this.controller,
    required this.dashboardController,
    required this.citasController,
    required this.onAppointmentsChanged,
    required this.notificationController,
  });

  @override
  State<ProfesionalHomeView> createState() => _ProfesionalHomeViewState();
}

class _ProfesionalHomeViewState extends State<ProfesionalHomeView> {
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
    final token = widget.controller.accessToken;

    if (token == null || widget.controller.user?.rol != 'profesional') {
      return;
    }

    await widget.dashboardController.cargar(token: token);

    if (!mounted || widget.controller.accessToken != token) {
      return;
    }

    if (widget.dashboardController.statusCode == 401) {
      await widget.controller.invalidarSesion(token: token);
    }
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.headingFor(context),
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            Icon(icon, color: colors.secondary, size: 42),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.headingFor(context),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              textAlign: TextAlign.center,

              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String message) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, color: colors.error, size: 38),

            const SizedBox(height: 12),

            Text(
              message,
              textAlign: TextAlign.center,

              style: TextStyle(color: colors.error),
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: widget.dashboardController.isLoading ? null : _cargar,

              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _operationalStatus(ProfesionalDashboard dashboard) {
    final estado = dashboard.estadoOperativo;

    final String message;
    final Color color;
    final Color background;
    final IconData icon;

    if (dashboard.perfilActivo) {
      message = 'Profesional activo';

      color = AppColors.successFor(context);
      background = AppColors.successBackgroundFor(context);

      icon = Icons.check_circle_outline;
    } else if (estado == 'Pendiente') {
      message = dashboard.puedeAtender
          ? 'Desactivación pendiente. Puedes finalizar '
                'las atenciones autorizadas.'
          : 'Tu perfil tiene una desactivación pendiente.';

      color = AppColors.warningFor(context);
      background = AppColors.warningBackgroundFor(context);

      icon = Icons.schedule;
    } else if (estado == 'Inactivo') {
      message = 'Tu perfil profesional está inactivo.';

      color = AppColors.dangerFor(context);
      background = AppColors.dangerBackgroundFor(context);

      icon = Icons.info_outline;
    } else {
      message = 'Tu perfil profesional no está habilitado.';

      color = AppColors.warningFor(context);
      background = AppColors.warningBackgroundFor(context);

      icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        children: [
          Icon(icon, color: color),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,

              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricas(ProfesionalMetricas metricas) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 2;

        const spacing = 12.0;

        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        final cards = [
          SigacMetricCard(
            label: 'Citas de hoy',
            value: metricas.hoy.toString(),
            icon: Icons.calendar_month_outlined,
            compact: true,
          ),

          SigacMetricCard(
            label: 'Pendientes',
            value: metricas.pendientes.toString(),
            icon: Icons.schedule,
            compact: true,
            color: AppColors.warningFor(context),
            backgroundColor: AppColors.warningBackgroundFor(context),
          ),

          SigacMetricCard(
            label: 'Confirmadas',
            value: metricas.confirmadas.toString(),
            icon: Icons.how_to_reg_outlined,
            compact: true,
            color: AppColors.infoFor(context),
            backgroundColor: AppColors.infoBackgroundFor(context),
          ),

          SigacMetricCard(
            label: 'Realizadas',
            value: metricas.realizadas.toString(),
            icon: Icons.check_circle_outline,
            compact: true,
            color: AppColors.successFor(context),
            backgroundColor: AppColors.successBackgroundFor(context),
          ),

          SigacMetricCard(
            label: 'Canceladas',
            value: metricas.canceladas.toString(),
            icon: Icons.event_busy_outlined,
            compact: true,
            color: AppColors.dangerFor(context),
            backgroundColor: AppColors.dangerBackgroundFor(context),
          ),

          SigacMetricCard(
            label: 'No asistió',
            value: metricas.noAsistio.toString(),
            icon: Icons.person_off_outlined,
            compact: true,
            color: AppColors.neutralFor(context),
            backgroundColor: AppColors.neutralBackgroundFor(context),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,

          children: cards.map((card) {
            return SizedBox(width: width, child: card);
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.controller,
        widget.dashboardController,
      ]),

      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        final auth = widget.controller;
        final controller = widget.dashboardController;

        final user = auth.user;
        final dashboard = controller.dashboard;

        if (!auth.isAuthenticated || user?.rol != 'profesional') {
          return const SizedBox.shrink();
        }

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
                    'Hola, ${user!.name}',

                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingFor(context),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Organiza tu jornada de atención.',

                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (controller.isLoading) ...[
                    LinearProgressIndicator(color: colors.secondary),

                    const SizedBox(height: 20),
                  ],

                  if (controller.error != null) ...[
                    _errorCard(controller.error!),

                    const SizedBox(height: 20),
                  ],

                  if (dashboard != null) ...[
                    _operationalStatus(dashboard),

                    const SizedBox(height: 24),

                    _sectionTitle('Resumen de hoy'),

                    const SizedBox(height: 14),

                    _metricas(dashboard.metricas),

                    const SizedBox(height: 28),

                    _sectionTitle('Próxima cita'),

                    const SizedBox(height: 14),

                    if (dashboard.proximaCita != null)
                      _tarjetaCita(dashboard.proximaCita!)
                    else
                      _emptyState(
                        icon: Icons.event_available_outlined,
                        title: 'Sin próximas citas',
                        description: 'No tienes próximas citas programadas.',
                      ),
                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: () {
                        context.go(AppRoutes.profesionalAgenda);
                      },

                      icon: const Icon(Icons.calendar_month),

                      label: const Text('Consultar mi agenda'),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () {
                        context.go(AppRoutes.profesionalCitas);
                      },

                      icon: const Icon(Icons.assignment_outlined),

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

  Widget _tarjetaCita(CitaProfesional cita) {
    return SigacAppointmentCard.profesional(
      cita: cita,

      action: SigacCompleteAppointmentAction(
        cita: cita,
        authController: widget.controller,
        controller: widget.citasController,
        onChanged: widget.onAppointmentsChanged,
      ),
    );
  }
}
