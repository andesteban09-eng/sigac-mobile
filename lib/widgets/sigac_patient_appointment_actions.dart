import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';

import '../controllers/auth_controller.dart';
import '../controllers/citas_paciente_controller.dart';

import '../models/api_exception.dart';
import '../models/cita.dart';
import '../models/horario_disponible.dart';

import '../views/paciente/reprogramar_cita_view.dart';

import 'sigac_patient_appointment_detail_sheet.dart';

class SigacPatientAppointmentActions extends StatefulWidget {
  final Cita cita;
  final AuthController authController;
  final CitasPacienteController controller;
  final Future<void> Function() onChanged;

  const SigacPatientAppointmentActions({
    super.key,
    required this.cita,
    required this.authController,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<SigacPatientAppointmentActions> createState() =>
      _SigacPatientAppointmentActionsState();
}

class _SigacPatientAppointmentActionsState
    extends State<SigacPatientAppointmentActions> {
  bool _isLoading = false;

  AuthController get _auth => widget.authController;

  CitasPacienteController get _controller => widget.controller;

  bool _sesionVigente(String token) {
    return _auth.accessToken == token && _auth.user?.rol == 'paciente';
  }

  Future<void> _abrir() async {
    final token = _auth.accessToken;

    if (token == null ||
        !_sesionVigente(token) ||
        _isLoading ||
        _controller.isSubmitting) {
      return;
    }

    final idcita = widget.cita.id;
    final actualizar = widget.onChanged;
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isLoading = true;
    });

    try {
      final cita = await _controller.obtener(token: token, idcita: idcita);

      if (!mounted || !_sesionVigente(token) || cita == null) {
        return;
      }

      final accion = await SigacPatientAppointmentDetailSheet.show(
        context,
        cita: cita,
        resultadoIncierto: _controller.requiereVerificacion(idcita),
      );

      if (!mounted ||
          !_sesionVigente(token) ||
          accion == null ||
          _controller.isSubmitting ||
          _controller.requiereVerificacion(idcita)) {
        return;
      }

      Cita? resultado;
      String mensaje;

      switch (accion) {
        case PatientAppointmentAction.editarDetalle:
          if (!cita.puedeEditarDetalle) return;

          final detalle = await _editarObservaciones(cita);

          if (!mounted ||
              !_sesionVigente(token) ||
              detalle == null ||
              _controller.isSubmitting) {
            return;
          }

          resultado = await _controller.editarDetalle(
            token: token,
            idcita: idcita,
            detalle: detalle.trim().isEmpty ? null : detalle.trim(),
          );

          mensaje = 'Observaciones actualizadas.';
          break;

        case PatientAppointmentAction.reprogramar:
          if (!cita.puedeReprogramar) return;

          final horario = await Navigator.of(context, rootNavigator: true)
              .push<HorarioDisponible>(
                MaterialPageRoute(
                  builder: (context) => ReprogramarCitaView(
                    cita: cita,
                    authController: _auth,
                    controller: _controller,
                  ),
                ),
              );

          if (!mounted ||
              !_sesionVigente(token) ||
              horario == null ||
              _controller.isSubmitting) {
            return;
          }

          resultado = await _controller.reprogramar(
            token: token,
            idcita: idcita,
            idHorario: horario.id,
          );

          mensaje = 'Cita reprogramada correctamente.';
          break;

        case PatientAppointmentAction.cancelar:
          if (!cita.puedeCancelar) return;

          final confirmado = await _confirmarCancelacion();

          if (!mounted ||
              !_sesionVigente(token) ||
              !confirmado ||
              _controller.isSubmitting) {
            return;
          }

          resultado = await _controller.cancelar(token: token, idcita: idcita);

          mensaje = 'Cita cancelada correctamente.';
          break;
      }

      if (!_sesionVigente(token) || resultado == null) {
        return;
      }

      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(mensaje)));
      }

      await actualizar();
    } on ApiException catch (e) {
      if (!_sesionVigente(token)) return;

      if (e.statusCode == 401) {
        await _auth.invalidarSesion(token: token);
        return;
      }

      final incierto = _controller.requiereVerificacion(idcita);

      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              incierto
                  ? 'No pudimos confirmar el resultado. '
                        'Consulta el estado actual de tu cita.'
                  : e.message,
            ),
          ),
        );
      }

      if (incierto ||
          e.statusCode == 403 ||
          e.statusCode == 404 ||
          e.statusCode == 409) {
        await actualizar();
      }
    } catch (_) {
      if (!_sesionVigente(token)) return;

      final incierto = _controller.requiereVerificacion(idcita);

      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              incierto
                  ? 'No pudimos confirmar la modificación. '
                        'No vuelvas a realizarla sin verificar '
                        'el estado de la cita.'
                  : 'No fue posible completar la consulta.',
            ),
          ),
        );
      }

      if (incierto) {
        await actualizar();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String?> _editarObservaciones(Cita cita) {
    return showDialog<String>(
      context: context,
      builder: (context) =>
          _EditarObservacionesDialog(detalle: cita.detalle ?? ''),
    );
  }

  Future<bool> _confirmarCancelacion() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            final colors = Theme.of(context).colorScheme;

            return AlertDialog(
              backgroundColor: colors.surface,

              title: Text(
                'Cancelar cita',
                style: TextStyle(
                  color: AppColors.headingFor(context),
                  fontWeight: FontWeight.w700,
                ),
              ),

              content: Text(
                '¿Estás seguro de que deseas cancelar '
                'esta cita?\n\n'
                'Esta acción no se puede deshacer.',
                style: TextStyle(color: colors.onSurface),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Conservar cita'),
                ),

                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  ),

                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Cancelar cita'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _controller]),
      builder: (context, child) {
        final incierto = _controller.requiereVerificacion(widget.cita.id);

        final procesando =
            _isLoading || _controller.citaEnProceso == widget.cita.id;

        return SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed:
                procesando ||
                    _controller.isSubmitting ||
                    _auth.accessToken == null ||
                    _auth.user?.rol != 'paciente'
                ? null
                : _abrir,

            icon: procesando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(incierto ? Icons.refresh : Icons.event_note_outlined),

            label: Text(
              procesando
                  ? 'Procesando...'
                  : incierto
                  ? 'Verificar cita'
                  : widget.cita.puedeGestionar
                  ? 'Gestionar cita'
                  : 'Consultar detalle',
            ),
          ),
        );
      },
    );
  }
}

class _EditarObservacionesDialog extends StatefulWidget {
  final String detalle;

  const _EditarObservacionesDialog({required this.detalle});

  @override
  State<_EditarObservacionesDialog> createState() =>
      _EditarObservacionesDialogState();
}

class _EditarObservacionesDialogState
    extends State<_EditarObservacionesDialog> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();

    _textController = TextEditingController(text: widget.detalle);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,

      title: Text(
        'Editar observaciones',
        style: TextStyle(
          color: AppColors.headingFor(context),
          fontWeight: FontWeight.w700,
        ),
      ),

      content: SingleChildScrollView(
        child: TextField(
          controller: _textController,
          maxLength: 100,
          maxLines: 4,

          decoration: const InputDecoration(
            labelText: 'Observaciones',
            hintText: 'Información adicional de tu cita',
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver'),
        ),

        FilledButton(
          onPressed: () {
            final detalle = _textController.text.trim();

            if (detalle.runes.length > 100) {
              return;
            }

            Navigator.of(context).pop(detalle);
          },

          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
