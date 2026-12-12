import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import '../controllers/paciente_dashboard_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/onboarding_controller.dart';

import '../views/auth/login_view.dart';
import '../views/onboarding/onboarding_view.dart';

import '../views/paciente/paciente_home_view.dart';
import '../views/profesional/profesional_home_view.dart';

import '../views/shared/splash_view.dart';
import '../views/shared/session_view.dart';
import '../views/shared/module_placeholder_view.dart';
import '../views/shared/unsupported_role_view.dart';

import '../widgets/sigac_navigation_shell.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create({
    required AuthController authController,
    required OnboardingController onboardingController,
    required PacienteDashboardController pacienteDashboardController,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.splash,

      refreshListenable: Listenable.merge([
        authController,
        onboardingController,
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
          return redirectTo(AppRoutes.login);
        }

        // 5. Autorización de rutas según el rol.
        final rol = authController.user?.rol;

        switch (rol) {
          case 'paciente':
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
            return LoginView(controller: authController);
          },
        ),

        GoRoute(
          path: AppRoutes.unsupportedRole,

          builder: (context, state) {
            return UnsupportedRoleView(controller: authController);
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
                    return PacienteHomeView(controller: authController,
                      dashboardController: pacienteDashboardController,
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
                    return const ModulePlaceholderView(
                      title: 'Agendar cita',
                      description: 'Consulta de servicios y disponibilidad.',
                      icon: Icons.calendar_month_outlined,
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
                    return const ModulePlaceholderView(
                      title: 'Mis citas',
                      description: 'Consulta y gestión de tus citas.',
                      icon: Icons.event_available_outlined,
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
                    return _buildProfile(authController);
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
                    return ProfesionalHomeView(controller: authController);
                  },
                ),
              ],
            ),

            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profesionalAgenda,

                  builder: (context, state) {
                    return const ModulePlaceholderView(
                      title: 'Mi agenda',
                      description: 'Consulta tu calendario profesional.',
                      icon: Icons.calendar_month_outlined,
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
                    return const ModulePlaceholderView(
                      title: 'Mis citas',
                      description: 'Consulta las citas asignadas.',
                      icon: Icons.assignment_outlined,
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
                    return _buildProfile(authController);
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

  static Widget _buildProfile(AuthController controller) {
    return ListenableBuilder(
      listenable: controller,

      builder: (context, child) {
        if (!controller.isAuthenticated || controller.user == null) {
          return const SizedBox.shrink();
        }

        return SessionView(controller: controller);
      },
    );
  }
}
