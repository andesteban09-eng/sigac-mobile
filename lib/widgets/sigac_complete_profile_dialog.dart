import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

class SigacCompleteProfileDialog extends StatelessWidget {
  const SigacCompleteProfileDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const SigacCompleteProfileDialog();
      },
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      icon: CircleAvatar(
        radius: 36,
        backgroundColor: colors.primaryContainer,
        child: Icon(
          Icons.person_add_alt_1_outlined,
          size: 36,
          color: colors.onPrimaryContainer,
        ),
      ),

      title: Text(
        'Completa tu perfil',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.headingFor(context),
          fontWeight: FontWeight.w700,
        ),
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Para agendar citas médicas en SIGAC, '
            'necesitamos que completes tu información personal.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurface),
          ),

          const SizedBox(height: 12),

          Text(
            'Puedes hacerlo ahora o continuar y '
            'completarla más adelante.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
          ),
        ],
      ),

      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            child: const Text('Completar mi perfil'),
          ),
        ),

        const SizedBox(height: 8),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('Ahora no'),
          ),
        ),
      ],
    );
  }
}
