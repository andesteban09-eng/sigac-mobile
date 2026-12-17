import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';
import '../../config/app_access_policy.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/sigac_logo.dart';

class UnsupportedRoleView extends StatelessWidget {
  final AuthController controller;

  const UnsupportedRoleView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final usuario = controller.user;

        if (usuario == null) {
          return const SizedBox.shrink();
        }

        final rol = usuario.rol;

        return Scaffold(
          backgroundColor: colors.surface,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SigacLogo(height: 90),

                      const SizedBox(height: 40),

                      Center(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.desktop_windows_outlined,
                            size: 48,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Acceso exclusivo desde la web',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.headingFor(context),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        AppAccessPolicy.restrictedAccessMessage(rol),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.infoBackgroundFor(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.infoFor(context),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                'SIGAC Móvil está disponible '
                                'para pacientes y profesionales '
                                'de la salud.',
                                style: TextStyle(
                                  color: AppColors.infoFor(context),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (controller.error != null) ...[
                        const SizedBox(height: 16),

                        Text(
                          controller.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.error),
                        ),
                      ],

                      const SizedBox(height: 32),

                      FilledButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () async {
                                await controller.logout();
                              },
                        icon: controller.isLoading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.primary,
                                ),
                              )
                            : const Icon(Icons.logout),
                        label: Text(
                          controller.isLoading
                              ? 'Cerrando sesión...'
                              : 'Volver al inicio de sesión',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
