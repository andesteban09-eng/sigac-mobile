import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../controllers/citas_profesional_controller.dart';
import '../models/api_exception.dart';
import '../models/cita_profesional.dart';
import '../config/app_colors.dart';

class SigacCompleteAppointmentAction extends StatelessWidget {
  final CitaProfesional cita;
  final AuthController authController;
  final CitasProfesionalController controller;
  final Future<void> Function() onChanged;

  const SigacCompleteAppointmentAction({
    super.key,
    required this.cita,
    required this.authController,
    required this.controller,
    required this.onChanged,
  });

  bool _sesionVigente(String token) {
    return authController.accessToken == token &&
        authController.user?.rol == 'profesional';
  }

  Future<void> _ejecutar(BuildContext context) async {
    final token = authController.accessToken;

    if (token == null || !_sesionVigente(token) || controller.isSubmitting) {
      return;
    }

    final verificar = controller.requiereVerificacion(cita.id);

    if (!verificar) {
      if (!cita.puedeRealizar) return;

      final confirmado = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          final colors = Theme.of(dialogContext).colorScheme;

          return AlertDialog(
            backgroundColor: colors.surface,

            icon: Icon(
              Icons.assignment_turned_in_outlined,
              color: colors.primary,
              size: 40,
            ),

            title: Text(
              'Registrar atención realizada',
              style: TextStyle(
                color: AppColors.headingFor(dialogContext),
                fontWeight: FontWeight.w700,
              ),
            ),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text(
                  '¿Confirmas que el paciente recibió '
                  'la atención correspondiente?',
                  style: TextStyle(color: colors.onSurface),
                ),

                const SizedBox(height: 16),

                Text(
                  cita.paciente?.nombre ?? 'Paciente no disponible',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingFor(dialogContext),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  cita.servicio?.nombre ?? 'Servicio médico',
                  style: TextStyle(color: colors.onSurface),
                ),

                const SizedBox(height: 16),

                Text(
                  'Esta operación cambiará el estado '
                  'de la cita a Realizada y no podrá '
                  'revertirse desde la aplicación.',
                  style: TextStyle(color: AppColors.warningFor(dialogContext)),
                ),
              ],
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
                child: const Text('Confirmar'),
              ),
            ],
          );
        },
      );

      if (!context.mounted ||
          confirmado != true ||
          !_sesionVigente(token) ||
          controller.isSubmitting) {
        return;
      }
    }

    final messenger = ScaffoldMessenger.of(context);

    String mensaje;
    bool actualizar = false;

    try {
      final resultado = verificar
          ? await controller.verificarResultado(token: token, idcita: cita.id)
          : await controller.realizar(token: token, idcita: cita.id);

      if (!_sesionVigente(token) || resultado == null) {
        return;
      }

      actualizar = true;

      if (resultado.estado == 'Realizada') {
        mensaje = verificar
            ? 'La atención ya se encuentra realizada.'
            : 'La atención fue registrada correctamente.';
      } else {
        mensaje = 'Estado actual: ${resultado.estado}.';

        if (controller.requiereVerificacion(cita.id)) {
          mensaje += ' La operación anterior todavía requiere verificación.';
        }
      }
    } on ApiException catch (exception) {
      if (!_sesionVigente(token)) return;

      if (exception.statusCode == 401) {
        await authController.invalidarSesion(token: token);
        return;
      }

      mensaje = exception.message;

      actualizar = const [403, 404, 409].contains(exception.statusCode);

      if (controller.requiereVerificacion(cita.id)) {
        mensaje =
            'No fue posible confirmar el resultado. '
            'Verifica el estado de la cita antes de continuar.';
      }
    } catch (_) {
      if (!_sesionVigente(token)) return;

      mensaje =
          'No fue posible confirmar el resultado. '
          'Verifica el estado de la cita antes de continuar.';
    }

    if (!_sesionVigente(token)) return;

    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(mensaje)));
    }

    if (actualizar && _sesionVigente(token)) {
      await onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, authController]),
      builder: (context, child) {
        if (!authController.isAuthenticated ||
            authController.user?.rol != 'profesional') {
          return const SizedBox.shrink();
        }

        final verificar = controller.requiereVerificacion(cita.id);

        if (!cita.puedeRealizar && !verificar) {
          return const SizedBox.shrink();
        }

        final procesando = controller.citaEnProceso == cita.id;

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: controller.isSubmitting
                  ? null
                  : () => _ejecutar(context),
              icon: procesando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      verificar
                          ? Icons.refresh
                          : Icons.assignment_turned_in_outlined,
                    ),
              label: Text(
                procesando
                    ? 'Procesando...'
                    : verificar
                    ? 'Verificar estado de la cita'
                    : 'Registrar atención realizada',
              ),
            ),
          ),
        );
      },
    );
  }
}
