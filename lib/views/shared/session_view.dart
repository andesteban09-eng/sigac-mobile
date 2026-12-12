import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';  
import '../../services/biometric_service.dart';
import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';

class SessionView extends StatelessWidget {
  final AuthController controller;

  const SessionView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final user = controller.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('SIGAC')),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                  size: 72,
                ),

                const SizedBox(height: 24),

                Text(
                  'Bienvenido, ${user.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),

                const SizedBox(height: 16),

                Text(user.fullName),
                Text(user.email),
                Text('ID: ${user.id}'),
                Text('Rol: ${user.rol}'),

                if (controller.error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    controller.error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],

                const SizedBox(height: 32),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: controller.isLoading
                      ? null
                      : () async {
                          await controller.logout();
                        },

                  icon: const Icon(Icons.logout),

                  label: Text(
                    controller.isLoading
                        ? 'Cerrando sesión...'
                        : 'Cerrar sesión',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
