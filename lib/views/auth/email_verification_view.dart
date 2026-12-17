import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../controllers/registration_controller.dart';
import '../../utils/auth_validators.dart';
import '../../widgets/sigac_auth_layout.dart';
import '../../widgets/sigac_auth_button.dart';
import '../../widgets/sigac_password_field.dart';
import '../../widgets/sigac_otp_form.dart';

class EmailVerificationView extends StatefulWidget {
  final RegistrationController controller;

  const EmailVerificationView({super.key, required this.controller});

  @override
  State<EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<EmailVerificationView> {
  final _formKey = GlobalKey<FormState>();

  final _password = TextEditingController();

  bool _requestingAgain = false;

  RegistrationController get controller => widget.controller;

  @override
  void dispose() {
    _password.dispose();

    super.dispose();
  }

  Future<void> _requestCode() async {
    if (controller.isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await controller.requestVerification(
      password: _password.text,
    );

    if (!mounted) {
      return;
    }

    _password.clear();

    if (success) {
      setState(() {
        _requestingAgain = false;
      });
    }
  }

  void _goToLogin() {
    controller.reset();

    _password.clear();

    context.go(AppRoutes.login);
  }

  Widget _errorMessage() {
    return SigacOtpError(message: controller.error);
  }

  Widget _requestForm() {
    final colors = Theme.of(context).colorScheme;
    final loading = controller.isLoading;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Solicitar código',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.headingFor(context),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Confirma tu contraseña para recibir '
            'un código de seguridad.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 20),

          Text(
            controller.email,
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          SigacPasswordField(
            controller: _password,
            enabled: !loading,
            validator: AuthValidators.password,
            errorText: controller.fieldError('password'),
            onChanged: (_) => controller.clearError(),
            onFieldSubmitted: (_) {
              if (controller.canResend) {
                _requestCode();
              }
            },
          ),

          _errorMessage(),

          const SizedBox(height: 28),

          SigacAuthButton(
            label: controller.resendRemainingSeconds > 0
                ? 'Espera ${controller.resendRemainingSeconds} s'
                : 'Enviar código',
            loading: loading,
            onPressed: controller.canResend ? _requestCode : null,
          ),

          if (_requestingAgain && controller.challenge != null)
            TextButton(
              onPressed: loading
                  ? null
                  : () {
                      _password.clear();

                      setState(() {
                        _requestingAgain = false;
                      });
                    },
              child: const Text('Volver al código anterior'),
            ),
        ],
      ),
    );
  }

  Widget _verificationForm() {
    return SigacOtpForm(
      key: ValueKey(controller.challenge?.challengeId),

      controller: controller,

      title: 'Verifica tu correo',

      description:
          'Ingresa el código de seis dígitos '
          'enviado a tu correo electrónico.',

      email: controller.email,

      verifyLabel: 'Verificar correo',

      canVerify: controller.canVerify,

      canResend: controller.canResend,

      uncertaintyMessage: controller.verificationUncertain
          ? 'Intenta iniciar sesión antes de '
                'solicitar otro código.'
          : null,

      onVerify: (otp) => controller.verify(otp: otp),

      onResend: () {
        controller.clearError();

        setState(() {
          _requestingAgain = true;
        });
      },
    );
  }

  Widget _successView() {
    return SigacOtpSuccess(
      title: '¡Correo verificado!',

      description:
          'Tu correo ha sido verificado correctamente. '
          'Ya puedes iniciar sesión en SIGAC.',

      onContinue: _goToLogin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final completed = controller.step == RegistrationStep.completed;

        final Widget content;

        if (completed) {
          content = _successView();
        } else if (_requestingAgain ||
            controller.step == RegistrationStep.requestVerification) {
          content = _requestForm();
        } else {
          content = _verificationForm();
        }

        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !controller.isLoading) {
              _goToLogin();
            }
          },
          child: SigacAuthLayout(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                content,

                if (!completed) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: controller.isLoading ? null : _goToLogin,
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
