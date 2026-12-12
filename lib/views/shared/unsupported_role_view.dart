import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';

class UnsupportedRoleView extends StatelessWidget {
  final AuthController controller;

  const UnsupportedRoleView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,

          builder: (context, child) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Image.asset('assets/images/logo-SIGAC.png', height: 100),

                    const SizedBox(height: 40),

                    const Icon(
                      Icons.desktop_windows_outlined,
                      color: AppColors.navy,
                      size: 72,
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Continúa en SIGAC Web',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Esta versión de SIGAC Móvil está '
                      'diseñada para pacientes y profesionales '
                      'de salud. Las funciones de tu rol '
                      'están disponibles en SIGAC Web.',
                      textAlign: TextAlign.center,

                      style: TextStyle(color: AppColors.muted, height: 1.5),
                    ),

                    if (controller.error != null) ...[
                      const SizedBox(height: 16),

                      Text(
                        controller.error!,
                        textAlign: TextAlign.center,

                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],

                    const SizedBox(height: 32),

                    FilledButton.icon(
                      onPressed: controller.isLoading
                          ? null
                          : () async {
                              await controller.logout();
                            },

                      icon: const Icon(Icons.logout),

                      label: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
