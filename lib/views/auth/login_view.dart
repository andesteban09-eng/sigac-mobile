import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/biometric_setup_dialog.dart';
import '../../widgets/sigac_auth_layout.dart';
import '../../widgets/sigac_auth_button.dart';
import '../../widgets/sigac_password_field.dart';
import '../../widgets/sigac_exit_dialog.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/registration_controller.dart';
import '../../utils/auth_validators.dart';

class LoginView extends StatefulWidget {
  final AuthController controller;
  final RegistrationController registrationController;

  const LoginView({
    super.key,
    required this.controller,
    required this.registrationController,
  });

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.controller.isLoading ||
        widget.registrationController.isLoading ||
        !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await widget.controller.login(
      email: _emailController.text.trim().toLowerCase(),
      password: _passwordController.text,
      requestBiometricSetup: () async {
        if (!mounted) {
          return false;
        }

        return BiometricSetupDialog.show(context);
      },
    );

    if (!mounted) {
      return;
    }

    if (success) {
      _passwordController.clear();
      return;
    }

    if (widget.controller.requiresEmailVerification) {
      await _verifyEmail();
    }
  }

  Future<void> _submitBiometric() async {
    FocusScope.of(context).unfocus();

    await widget.controller.loginWithBiometrics();
  }

  void _register() {
    widget.controller.clearError();
    widget.registrationController.reset();

    _passwordController.clear();

    context.go(AppRoutes.register);
  }

  Future<void> _verifyEmail() async {
    final auth = widget.controller;
    final registration = widget.registrationController;

    if (auth.isLoading ||
        auth.isAuthenticated ||
        registration.isLoading ||
        !auth.requiresEmailVerification) {
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;

    auth.clearError();

    registration.startVerification(email: email);

    await registration.requestVerification(password: password);

    if (!mounted) {
      return;
    }

    _passwordController.clear();

    context.go(AppRoutes.emailVerification);
  }

  Widget _biometricSection(bool loading) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        const SizedBox(height: 24),

        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'o accede con',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),

        const SizedBox(height: 16),

        IconButton(
          tooltip: 'Acceso biométrico',
          onPressed: loading ? null : _submitBiometric,
          style: IconButton.styleFrom(
            foregroundColor: colors.primary,
            minimumSize: const Size(64, 64),
            side: BorderSide(color: colors.outlineVariant),
            shape: const CircleBorder(),
          ),
          icon: const Icon(Icons.fingerprint, size: 38),
        ),

        const SizedBox(height: 8),

        Text(
          'Acceso biométrico',
          style: TextStyle(color: colors.onSurface, fontSize: 13),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  void _forgotPassword() {
    if (widget.controller.isLoading ||
        widget.registrationController.isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();

    widget.controller.clearError();
    widget.registrationController.reset();

    _passwordController.clear();

    context.go(AppRoutes.passwordRecovery, extra: _emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SigacAuthLayout(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.controller,
          widget.registrationController,
        ]),
        builder: (context, child) {
          final loading =
              widget.controller.isLoading ||
              widget.registrationController.isLoading;

          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop && !loading) {
                SigacExitDialog.confirmar(context);
              }
            },
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Iniciar sesión',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingFor(context),
                    ),
                  ),

                  const SizedBox(height: 28),

                  TextFormField(
                    controller: _emailController,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: AuthValidators.email,
                    onChanged: (_) => widget.controller.clearError(),
                  ),

                  const SizedBox(height: 20),

                  SigacPasswordField(
                    controller: _passwordController,
                    enabled: !loading,
                    validator: AuthValidators.password,
                    onChanged: (_) => widget.controller.clearError(),
                    onFieldSubmitted: (_) {
                      if (!loading) {
                        _submit();
                      }
                    },
                  ),

                  if (widget.controller.error != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      widget.controller.error!,
                      style: TextStyle(color: colors.error, fontSize: 14),
                    ),
                  ],

                  const SizedBox(height: 32),

                  SigacAuthButton(
                    label: widget.registrationController.isLoading
                        ? 'Solicitando código...'
                        : 'Iniciar sesión',
                    loading: loading,
                    onPressed: loading ? null : _submit,
                  ),

                  const SizedBox(height: 14),

                  if (widget.controller.biometricEnabled)
                    _biometricSection(loading),

                  OutlinedButton(
                    onPressed: loading ? null : _register,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.primary),
                      minimumSize: const Size(double.infinity, 52),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Registrarme'),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: loading ? null : _forgotPassword,
                    child: const Text('Olvidé mi contraseña'),
                  ),

                  const SizedBox(height: 48),

                  Text(
                    'Versión 0.1.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
