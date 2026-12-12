import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../config/app_colors.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,

      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.white,

        indicatorColor: AppColors.aquaLight,

        selectedIndex: navigationShell.currentIndex,

        onDestinationSelected: _onDestinationSelected,

        destinations: destinations,
      ),
    );
  }
}
