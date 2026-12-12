import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

class BiometricSetupDialog extends StatelessWidget {
  const BiometricSetupDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,

          builder: (context) {
            return const BiometricSetupDialog();
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      title: const Column(
        children: [
          Icon(Icons.fingerprint, size: 64, color: AppColors.navy),

          SizedBox(height: 20),

          Text(
            'Activa el acceso biométrico',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),

      content: const Text(
        'Accede a SIGAC de forma rápida y segura '
        'utilizando la biometría de tu dispositivo, '
        'sin introducir nuevamente tu contraseña.',
        textAlign: TextAlign.center,

        style: TextStyle(color: AppColors.muted, height: 1.5),
      ),

      actionsAlignment: MainAxisAlignment.center,

      actions: [
        SizedBox(
          width: double.infinity,

          child: FilledButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },

            style: FilledButton.styleFrom(shape: const StadiumBorder()),

            child: const Text('Activar acceso biométrico'),
          ),
        ),

        SizedBox(
          width: double.infinity,

          child: TextButton(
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
