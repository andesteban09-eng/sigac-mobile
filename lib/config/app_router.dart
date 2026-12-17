import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_access_policy.dart';
import 'app_routes.dart';
import '../services/auth_service.dart';

import '../controllers/paciente_dashboard_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/agendamiento_controller.dart';
import '../controllers/registration_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../controllers/profesional_dashboard_controller.dart';
import '../controllers/citas_paciente_controller.dart';
import '../controllers/agenda_profesional_controller.dart';
import '../controllers/citas_profesional_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/notification_controller.dart';
import '../controllers/appearance_controller.dart';

import '../views/shared/settings_view.dart';
import '../views/shared/notificaciones_view.dart';
import '../views/auth/login_view.dart';
import '../views/onboarding/onboarding_view.dart';
import '../views/auth/register_view.dart';
import '../views/auth/password_recovery_view.dart';
import '../views/auth/email_verification_view.dart';
import '../views/paciente/paciente_home_view.dart';
import '../views/profesional/profesional_home_view.dart';
import '../views/profesional/agenda_profesional_view.dart';
import '../views/paciente/agendamiento/agendamiento_view.dart';
import '../views/shared/splash_view.dart';
import '../views/shared/session_view.dart';
import '../views/shared/unsupported_role_view.dart';
import '../views/profesional/citas_profesional_view.dart';
import '../views/paciente/citas_paciente_view.dart';
import '../widgets/sigac_navigation_shell.dart';
import '../views/shared/password_change_view.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create({
    required AuthController authController,

    required AppearanceController appearanceController,

    required RegistrationController registrationController,

    required AuthService authService,

    required NotificationController notificationController,

    required OnboardingController onboardingController,

    required PacienteDashboardController pacienteDashboardController,

    required ProfesionalDashboardController profesionalDashboardController,

    required AgendamientoController agendamientoController,

    required ProfileController profileController,

    required Future<void> Function() onProfileChanged,

    required AgendaProfesionalController agendaProfesionalController,

    required CitasProfesionalController citasProfesionalController,

    required CitasPacienteController citasPacienteController,

    required Future<void> Function() onPatientAppointmentsChanged,

    required Future<void> Function() onProfessionalAppointmentsChanged,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.splash,

      refreshListenable: Listenable.merge([
        authController,
        onboardingController,
        pacienteDashboardController,
      ]),

      redirect: (context, state) {
        final location = state.uri.path;

        String? redirectTo(String destination) {
          return location == destination ? null : destination;
        }

        // 1. Inicialización del onboarding.
        if (onboardingController.isInitializing) {
          return redirectTo(AppRoutes.splash);
        }

        // 2. Primer inicio de la aplicación.
        if (!onboardingController.isCompleted) {
          return redirectTo(AppRoutes.onboarding);
        }

        // 3. Restauración de la sesión.
        if (authController.isInitializing || authController.restorationFailed) {
          return redirectTo(AppRoutes.splash);
        }

        // 4. Usuario no autenticado.
        if (!authController.isAuthenticated) {
          if (location == AppRoutes.login) {
            return null;
          }

          if (location == AppRoutes.register) {
            return null;
          }

          if (location == AppRoutes.emailVerification) {
            if (registrationController.step == RegistrationStep.registration ||
                registrationController.email.isEmpty) {
              return redirectTo(AppRoutes.login);
            }

            return null;
          }

          if (location == AppRoutes.passwordRecovery) {
            return null;
          }

          return redirectTo(AppRoutes.login);
        }

        // 5. Autorización de rutas según el rol.
        final rol = authController.user?.rol.toLowerCase();

        if (!AppAccessPolicy.canAccessMobile(rol)) {
          return redirectTo(AppRoutes.unsupportedRole);
        }

        // Rutas privadas compartidas entre los roles móviles.
        if (location == AppRoutes.notificaciones ||
            location == AppRoutes.passwordChange ||
            location == AppRoutes.settings) {
          return null;
        }

        switch (rol) {
          case 'paciente':
            if (location == AppRoutes.pacienteAgendar) {
              final dashboard = pacienteDashboardController.dashboard;

              // Todavía no conocemos el estado del perfil.
              if (dashboard == null) {
                return redirectTo(AppRoutes.pacienteHome);
              }

              // El paciente debe completar su perfil.
              if (!dashboard.perfilCompleto) {
                return redirectTo(AppRoutes.pacientePerfil);
              }
            }

            if (location.startsWith('/paciente/')) {
              return null;
            }

            return redirectTo(AppRoutes.pacienteHome);

          case 'profesional':
            if (location.startsWith('/profesional/')) {
              return null;
            }

            return redirectTo(AppRoutes.profesionalHome);

          default:
            return redirectTo(AppRoutes.unsupportedRole);
        }
      },

      routes: [
        // Rutas públicas.

        GoRoute(
          path: AppRoutes.splash,

          builder: (context, state) {
            return SplashView(controller: authController);
          },
        ),

        GoRoute(
          path: AppRoutes.onboarding,

          builder: (context, state) {
            return OnboardingView(
              controller: onboardingController,

              onCompleted: () async {
                // La inicialización se coordina en main.dart.
              },
            );
          },
        ),

        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) {
            return LoginView(
              controller: authController,
              registrationController: registrationController,
            );
          },
        ),

        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) {
            return RegisterView(controller: registrationController);
          },
        ),

        GoRoute(
          path: AppRoutes.emailVerification,
          builder: (context, state) {
            return EmailVerificationView(controller: registrationController);
          },
        ),

        GoRoute(
          path: AppRoutes.passwordRecovery,

          builder: (context, state) {
            final extra = state.extra;

            return PasswordRecoveryView(
              authService: authService,

              initialEmail: extra is String ? extra : '',
            );
          },
        ),

        GoRoute(
          path: AppRoutes.unsupportedRole,

          builder: (context, state) {
            return UnsupportedRoleView(controller: authController);
          },
        ),

        // Rutas privadas compartidas.
        GoRoute(
          path: AppRoutes.passwordChange,
          builder: (context, state) {
            final token = authController.accessToken;

            if (token == null) {
              return const SizedBox.shrink();
            }

            return PasswordChangeView(
              key: ValueKey(token),
              authController: authController,
              authService: authService,
              token: token,
            );
          },
        ),

        GoRoute(
          path: AppRoutes.notificaciones,
          builder: (context, state) {
            return NotificacionesView(controller: notificationController);
          },
        ),

        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) {
            return SettingsView(controller: appearanceController);
          },
        ),

        // Navegación del paciente.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return SigacNavigationShell(
              navigationShell: navigationShell,

              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Inicio',
                ),

                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: 'Agendar',
                ),

                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Mis citas',
                ),

                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Perfil',
                ),
              ],
            );
          },

          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pacienteHome,

                  builder: (context, state) {
                    return PacienteHomeView(
                      controller: authController,

                      dashboardController: pacienteDashboardController,

                      citasController: citasPacienteController,

                      onAppointmentsChanged: onPatientAppointmentsChanged,

                      notificationController: notificationController,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pacienteAgendar,

                  builder: (context, state) {
                    return AgendamientoView(
                      authController: authController,
                      controller: agendamientoController,
                      dashboardController: pacienteDashboardController,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pacienteCitas,

                  builder: (context, state) {
                    return CitasPacienteView(
                      authController: authController,

                      controller: citasPacienteController,

                      onAppointmentsChanged: onPatientAppointmentsChanged,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pacientePerfil,

                  builder: (context, state) {
                    return _buildProfile(
                      authController,
                      profileController,
                      onProfileChanged,
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Navegación del profesional.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return SigacNavigationShell(
              navigationShell: navigationShell,

              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Inicio',
                ),

                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Agenda',
                ),

                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Citas',
                ),

                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Perfil',
                ),
              ],
            );
          },

          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profesionalHome,

                  builder: (context, state) {
                    return ProfesionalHomeView(
                      controller: authController,

                      dashboardController: profesionalDashboardController,

                      citasController: citasProfesionalController,

                      onAppointmentsChanged: onProfessionalAppointmentsChanged,

                      notificationController: notificationController,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profesionalAgenda,

                  builder: (context, state) {
                    return AgendaProfesionalView(
                      authController: authController,

                      controller: agendaProfesionalController,

                      citasController: citasProfesionalController,

                      onAppointmentsChanged: onProfessionalAppointmentsChanged,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profesionalCitas,

                  builder: (context, state) {
                    return CitasProfesionalView(
                      authController: authController,

                      controller: citasProfesionalController,

                      onAppointmentsChanged: onProfessionalAppointmentsChanged,
                    );
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profesionalPerfil,

                  builder: (context, state) {
                    return _buildProfile(
                      authController,
                      profileController,
                      onProfileChanged,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],

      errorBuilder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('SIGAC')),

          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Text('La página no está disponible.'),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: () {
                    context.go(AppRoutes.login);
                  },

                  child: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildProfile(
    AuthController controller,
    ProfileController profileController,
    Future<void> Function() onProfileChanged,
  ) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        if (!controller.isAuthenticated || controller.user == null) {
          return const SizedBox.shrink();
        }

        return SessionView(
          controller: controller,
          profileController: profileController,
          onProfileChanged: onProfileChanged,
        );
      },
    );
  }
}
