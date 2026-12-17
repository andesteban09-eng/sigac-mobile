import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/sigac_logo.dart';

class SplashView extends StatelessWidget {
  final AuthController controller;

  const SplashView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SigacLogo(width: 260),

                const SizedBox(height: 48),

                if (controller.isInitializing) ...[
                  CircularProgressIndicator(
                    color: colors.primary,
                    strokeWidth: 3,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Verificando sesión...',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ] else ...[
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 48,
                    color: colors.onSurfaceVariant,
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
