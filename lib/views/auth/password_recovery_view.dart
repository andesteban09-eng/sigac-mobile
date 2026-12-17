import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';

import '../../controllers/password_recovery_controller.dart';
import '../../services/auth_service.dart';
import '../../utils/auth_validators.dart';

import '../../widgets/sigac_auth_layout.dart';
import '../../widgets/sigac_auth_button.dart';
import '../../widgets/sigac_password_field.dart';
import '../../widgets/sigac_otp_form.dart';

class PasswordRecoveryView extends StatefulWidget {
  final AuthService authService;
  final String initialEmail;

  const PasswordRecoveryView({
    super.key,
    required this.authService,
    this.initialEmail = '',
  });

  @override
  State<PasswordRecoveryView> createState() => _PasswordRecoveryViewState();
}

class _PasswordRecoveryViewState extends State<PasswordRecoveryView> {
  final _formKey = GlobalKey<FormState>();

  late final PasswordRecoveryController _controller;

  late final TextEditingController _email;

  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = PasswordRecoveryController(widget.authService);

    _email = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _controller.dispose();

    _email.dispose();
    _password.dispose();
    _confirmation.dispose();

    super.dispose();
  }

  Future<void> _requestCode() async {
    if (!_controller.canRequest || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _controller.requestRecovery(email: _email.text.trim().toLowerCase());
  }

  Future<void> _confirmPassword() async {
    if (!_controller.canConfirm || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await _controller.confirm(
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );

    if (!mounted) {
      return;
    }

    if (success || _controller.confirmationUncertain) {
      _password.clear();
      _confirmation.clear();
    }
  }

  void _restart() {
    _password.clear();
    _confirmation.clear();

    _controller.reset();
  }

  void _goToLogin() {
    context.go(AppRoutes.login);
  }

  Widget _identificationForm() {
    final colors = Theme.of(context).colorScheme;
    final loading = _controller.isLoading;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.lock_reset_outlined, size: 64, color: colors.primary),

          const SizedBox(height: 24),

          Text(
            'Recuperar contraseña',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.headingFor(context),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Ingresa el correo electrónico asociado '
            'a tu cuenta de SIGAC.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 28),

          const Text(
            'Ingresa el correo electrónico asociado '
            'a tu cuenta de SIGAC.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          TextFormField(
            controller: _email,
            enabled: !loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: const Icon(Icons.mail_outline),
              errorText: _controller.fieldError('email'),
            ),
            validator: AuthValidators.email,
            onChanged: (_) => _controller.clearError(),
            onFieldSubmitted: (_) => _requestCode(),
          ),

          SigacOtpError(message: _controller.error),

          const SizedBox(height: 28),

          SigacAuthButton(
            label: _controller.resendRemainingSeconds > 0
                ? 'Espera '
                      '${_controller.resendRemainingSeconds} s'
                : 'Enviar código',
            loading: loading,
            onPressed: _controller.canRequest ? _requestCode : null,
          ),
        ],
      ),
    );
  }

  Widget _verificationForm() {
    return SigacOtpForm(
      key: ValueKey(_controller.challenge?.challengeId),

      controller: _controller,

      title: 'Código de seguridad',

      description:
          'Si tu cuenta está habilitada, recibirás '
          'un código de seis dígitos en tu correo.',

      email: _controller.email,

      verifyLabel: 'Verificar código',

      canVerify: _controller.canVerify,

      canResend: _controller.canResend,

      uncertaintyMessage: _controller.verificationUncertain
          ? 'No fue posible confirmar la verificación. '
                'Solicita un nuevo código.'
          : null,

      onVerify: (otp) => _controller.verify(otp: otp),

      onResend: () {
        _controller.resend();
      },
    );
  }

  Widget _newPasswordForm() {
    final colors = Theme.of(context).colorScheme;
    final enabled = _controller.canConfirm && !_controller.isLoading;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.lock_outline, size: 64, color: colors.primary),

          const SizedBox(height: 24),

          Text(
            'Nueva contraseña',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.headingFor(context),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Establece una nueva contraseña '
            'para acceder a SIGAC.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 28),

          SigacPasswordField(
            controller: _password,
            labelText: 'Nueva contraseña',
            enabled: enabled,
            validator: AuthValidators.password,
            errorText: _controller.fieldError('password'),
            onChanged: (_) => _controller.clearError(),
          ),

          const SizedBox(height: 20),

          SigacPasswordField(
            controller: _confirmation,
            labelText: 'Confirmar contraseña',
            enabled: enabled,
            validator: (value) =>
                AuthValidators.confirmPassword(value, _password.text),
            errorText: _controller.fieldError('password_confirmation'),
            onChanged: (_) => _controller.clearError(),
            onFieldSubmitted: (_) => _confirmPassword(),
          ),

          const SizedBox(height: 20),

          if (!_controller.confirmationUncertain)
            SigacOtpDeadline(controller: _controller),

          SigacOtpError(message: _controller.error),
          if (_controller.confirmationUncertain) ...[
            const SizedBox(height: 16),

            Text(
              'No fue posible confirmar si la contraseña '
              'se actualizó. Intenta iniciar sesión con '
              'la nueva contraseña antes de repetir '
              'el procedimiento.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.warningFor(context)),
            ),
          ],
          const SizedBox(height: 28),

          SigacAuthButton(
            label: 'Restablecer contraseña',
            loading: _controller.isLoading,
            onPressed: _controller.canConfirm ? _confirmPassword : null,
          ),

          if (!_controller.confirmationUncertain)
            TextButton(
              onPressed: _controller.isLoading ? null : _restart,
              child: const Text('Reiniciar recuperación'),
            ),
        ],
      ),
    );
  }

  Widget _content() {
    switch (_controller.step) {
      case PasswordRecoveryStep.identification:
        return _identificationForm();

      case PasswordRecoveryStep.verification:
        return _verificationForm();

      case PasswordRecoveryStep.newPassword:
        return _newPasswordForm();

      case PasswordRecoveryStep.completed:
        return SigacOtpSuccess(
          title: '¡Contraseña actualizada!',

          description:
              'Tu contraseña ha sido restablecida '
              'correctamente. Inicia sesión con '
              'tus nuevas credenciales.',

          onContinue: _goToLogin,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,

      builder: (context, child) {
        final completed = _controller.step == PasswordRecoveryStep.completed;

        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !_controller.isLoading) {
              _goToLogin();
            }
          },

          child: SigacAuthLayout(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                _content(),

                if (!completed) ...[
                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: _controller.isLoading ? null : _goToLogin,

                    child: const Text('Volver al inicio de sesión'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
