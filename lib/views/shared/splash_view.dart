import 'package:material_ui/material_ui.dart';

import '../../../config/app_colors.dart';
import '../../../controllers/auth_controller.dart';

class SplashView extends StatelessWidget {
  final AuthController controller;

  const SplashView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Image.asset(
                  'assets/images/logo-SIGAC.png',
                  width: 260,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 48),

                if (controller.isInitializing) ...[
                  const CircularProgressIndicator(
                    color: AppColors.navy,
                    strokeWidth: 3,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Verificando sesión...',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ] else ...[
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 48,
                    color: AppColors.muted,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    controller.error ?? 'No fue posible conectar con SIGAC.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: () async {
                      await controller.restoreSession();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
