import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class SigacExitDialog {
  SigacExitDialog._();

  static bool _isShowing = false;

  static Future<void> confirmar(BuildContext context) async {
    if (_isShowing || !context.mounted) return;

    _isShowing = true;

    try {
      final salir = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(Icons.exit_to_app),
            title: const Text('¿Salir de SIGAC?'),
            content: const Text(
              '¿Estás seguro de que deseas salir '
              'de la aplicación?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('Salir'),
              ),
            ],
          );
        },
      );

      if (salir == true && context.mounted) {
        await SystemNavigator.pop();
      }
    } finally {
      _isShowing = false;
    }
  }
}
