import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import 'sigac_exit_dialog.dart';

class SigacNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final List<NavigationDestination> destinations;

  const SigacNavigationShell({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  Future<void> _retroceder(BuildContext context) async {
    final router = GoRouter.of(context);

    final location = router.routeInformationProvider.value.uri.path;

    // El agendamiento gestiona sus propios pasos
    // mediante su PopScope.
    if (location == AppRoutes.pacienteAgendar) {
      return;
    }

    if (navigationShell.currentIndex != 0) {
      navigationShell.goBranch(0, initialLocation: true);

      return;
    }

    await SigacExitDialog.confirmar(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _retroceder(context);
        }
      },
      child: Scaffold(
        body: navigationShell,

        bottomNavigationBar: NavigationBar(
          backgroundColor: colors.surface,
          indicatorColor: colors.primaryContainer,

          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: destinations,
        ),
      ),
    );
  }
}
