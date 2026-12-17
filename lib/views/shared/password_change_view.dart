import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/password_change_controller.dart';

import '../../services/auth_service.dart';

import '../../utils/auth_validators.dart';

import '../../widgets/sigac_auth_layout.dart';
import '../../widgets/sigac_auth_button.dart';
import '../../widgets/sigac_password_field.dart';
import '../../widgets/sigac_otp_form.dart';

class PasswordChangeView extends StatefulWidget {
  final AuthController authController;
  final AuthService authService;
  final String token;

  const PasswordChangeView({
    super.key,
    required this.authController,
    required this.authService,
    required this.token,
  });

  @override
  State<PasswordChangeView> createState() => _PasswordChangeViewState();
}

class _PasswordChangeViewState extends State<PasswordChangeView> {
  final _formKey = GlobalKey<FormState>();

  final _currentPassword = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  late final PasswordChangeController _controller;

  late final String _email;

  @override
  void initState() {
    super.initState();

    _email = widget.authController.user?.email ?? '';

    _controller = PasswordChangeController(
      authService: widget.authService,
      authController: widget.authController,
      token: widget.token,
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    _currentPassword.dispose();
    _password.dispose();
    _confirmation.dispose();

    super.dispose();
  }

  void _clearPasswords() {
    _currentPassword.clear();
    _password.clear();
    _confirmation.clear();
  }

  Future<void> _requestCode() async {
    if (!_controller.canRequest ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _controller.requestChange(currentPassword: _currentPassword.text);

    if (!mounted) {
      return;
    }

    _currentPassword.clear();
  }

  Future<void> _resendCode() async {
    if (!_controller.canResend) {
      return;
    }

    final currentPassword = await showDialog<String>(
      context: context,
      builder: (_) => const _CurrentPasswordDialog(),
    );

    if (!mounted || currentPassword == null || !_controller.canResend) {
      return;
    }

    await _controller.resend(currentPassword: currentPassword);
  }

  Future<void> _confirmPassword() async {
    if (!_controller.canConfirm ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _controller.confirm(
      currentPassword: _currentPassword.text,
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );

    if (!mounted) {
      return;
    }

    _clearPasswords();
  }

  void _restart() {
    _clearPasswords();

    _controller.reset();
  }

  Widget _heading({
    required IconData icon,
    required String title,
    required String description,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Icon(icon, size: 64, color: colors.primary),

        const SizedBox(height: 24),

        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.headingFor(context),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 28),
      ],
    );
  }

  Widget _currentPasswordForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(
            icon: Icons.lock_outline,
            title: 'Cambiar contraseña',
            description:
                'Confirma tu contraseña actual para '
                'enviar un código de seguridad a tu correo.',
          ),

          SigacPasswordField(
            controller: _currentPassword,
            labelText: 'Contraseña actual',
            enabled: !_controller.isLoading,
            validator: AuthValidators.password,
            errorText: _controller.fieldError('current_password'),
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
            loading: _controller.isLoading,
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
          'Ingresa el código de seis dígitos '
          'enviado a tu correo electrónico.',
      email: _email,
      verifyLabel: 'Verificar código',
      canVerify: _controller.canVerify,
      canResend: _controller.canResend,
      uncertaintyMessage: _controller.verificationUncertain
          ? 'Solicita un nuevo código de seguridad.'
          : null,
      onVerify: (otp) => _controller.verify(otp: otp),
      onResend: _resendCode,
    );
  }

  Widget _newPasswordForm() {
    final enabled = _controller.canConfirm;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading(
            icon: Icons.lock_reset_outlined,
            title: 'Nueva contraseña',
            description:
                'Establece tu nueva contraseña. '
                'Por seguridad, se cerrarán todas '
                'tus sesiones anteriores.',
          ),

          // Contraseña actual.
          SigacPasswordField(
            controller: _currentPassword,
            labelText: 'Contraseña actual',
            enabled: enabled,
            validator: AuthValidators.password,
            errorText: _controller.fieldError('current_password'),
            onChanged: (_) => _controller.clearError(),
            textInputAction: TextInputAction.next,
          ),

          const SizedBox(height: 20),

          // Nueva contraseña.
          SigacPasswordField(
            controller: _password,
            labelText: 'Nueva contraseña',
            newPassword: true,
            enabled: enabled,
            validator: AuthValidators.password,
            errorText: _controller.fieldError('password'),
            onChanged: (_) => _controller.clearError(),
            textInputAction: TextInputAction.next,
          ),

          const SizedBox(height: 20),

          // Confirmación de la nueva contraseña.
          SigacPasswordField(
            controller: _confirmation,
            labelText: 'Confirmar contraseña',
            newPassword: true,
            enabled: enabled,
            validator: (value) =>
                AuthValidators.confirmPassword(value, _password.text),
            errorText: _controller.fieldError('password_confirmation'),
            onChanged: (_) => _controller.clearError(),
            onFieldSubmitted: (_) => _confirmPassword(),
          ),

          const SizedBox(height: 20),

          SigacOtpDeadline(controller: _controller),

          SigacOtpError(message: _controller.error),

          const SizedBox(height: 28),

          SigacAuthButton(
            label: 'Cambiar contraseña',
            loading: _controller.isLoading,
            onPressed: enabled ? _confirmPassword : null,
          ),

          TextButton(
            onPressed:
                _controller.resendAvailable &&
                    !_controller.confirmationUncertain
                ? _restart
                : null,
            child: const Text('Reiniciar procedimiento'),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    final colors = Theme.of(context).colorScheme;

    switch (_controller.step) {
      case PasswordChangeStep.currentPassword:
        return _currentPasswordForm();

      case PasswordChangeStep.verification:
        return _verificationForm();

      case PasswordChangeStep.newPassword:
        return _newPasswordForm();

      case PasswordChangeStep.completed:
        return Column(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 88,
              color: AppColors.successFor(context),
            ),

            const SizedBox(height: 24),

            Text(
              '¡Contraseña actualizada!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.headingFor(context),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Cerrando tus sesiones anteriores...',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, widget.authController]),
      builder: (context, child) {
        final completed = _controller.step == PasswordChangeStep.completed;

        final busy = _controller.isLoading || widget.authController.isLoading;

        return PopScope(
          canPop: !busy && !completed,
          child: SigacAuthLayout(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _content(),

                if (!completed) ...[
                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: busy ? null : () => Navigator.of(context).pop(),
                    child: const Text('Volver al perfil'),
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

class _CurrentPasswordDialog extends StatefulWidget {
  const _CurrentPasswordDialog();

  @override
  State<_CurrentPasswordDialog> createState() => _CurrentPasswordDialogState();
}

class _CurrentPasswordDialogState extends State<_CurrentPasswordDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colors.surface,

      title: Text(
        'Confirmar identidad',
        style: TextStyle(
          color: AppColors.headingFor(context),
          fontWeight: FontWeight.w700,
        ),
      ),

      content: Form(
        key: _formKey,
        child: SigacPasswordField(
          controller: _controller,
          labelText: 'Contraseña actual',
          validator: AuthValidators.password,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),

        FilledButton(onPressed: _submit, child: const Text('Reenviar código')),
      ],
    );
  }
}
