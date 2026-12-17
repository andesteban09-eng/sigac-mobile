import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../config/app_routes.dart';
import '../controllers/notification_controller.dart';

class SigacNotificationBell extends StatelessWidget {
  final NotificationController controller;

  const SigacNotificationBell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final cantidad = controller.noLeidas;

        final tienePendientes = cantidad != null && cantidad > 0;

        return IconButton(
          tooltip: cantidad == null
              ? 'Notificaciones'
              : 'Notificaciones: $cantidad sin leer',
          onPressed: () {
            context.push(AppRoutes.notificaciones);
          },
          icon: Badge(
            isLabelVisible: tienePendientes,
            label: Text(
              cantidad == null
                  ? ''
                  : cantidad > 99
                  ? '99+'
                  : cantidad.toString(),
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
