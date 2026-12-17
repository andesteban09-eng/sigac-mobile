import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../controllers/registration_controller.dart';
import '../../utils/auth_validators.dart';
import '../../widgets/sigac_auth_layout.dart';
import '../../widgets/sigac_auth_button.dart';
import '../../widgets/sigac_password_field.dart';

class RegisterView extends StatefulWidget {
  final RegistrationController controller;

  const RegisterView({super.key, required this.controller});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  RegistrationController get controller => widget.controller;

  Future<void> _submit() async {
    if (controller.isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final registered = await controller.register(
      name: _name.text,
      lastName: _lastName.text,
      email: _email.text,
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );

    if (!mounted) {
      return;
    }

    if (registered) {
      await controller.requestVerification(password: _password.text);
    }

    if (!mounted) {
      return;
    }

    if (controller.step != RegistrationStep.registration) {
      _password.clear();
      _confirmation.clear();

      context.go(AppRoutes.emailVerification);
    }
  }

  void _goToLogin() {
    controller.reset();

    _password.clear();
    _confirmation.clear();

    context.go(AppRoutes.login);
  }

  @override
  void dispose() {
    _name.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final loading = controller.isLoading;

        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !loading) {
              context.go(AppRoutes.login);
            }
          },
          child: SigacAuthLayout(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Crear cuenta',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingFor(context),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Regístrate para gestionar tus citas.',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),

                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _name,
                    enabled: !loading,
                    maxLength: 255,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    decoration: InputDecoration(
                      labelText: 'Nombres',
                      counterText: '',
                      prefixIcon: const Icon(Icons.person_outline),
                      errorText: controller.fieldError('name'),
                    ),
                    validator: AuthValidators.requiredText,
                    onChanged: (_) => controller.clearError(),
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _lastName,
                    enabled: !loading,
                    maxLength: 255,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.familyName],
                    decoration: InputDecoration(
                      labelText: 'Apellidos',
                      counterText: '',
                      prefixIcon: const Icon(Icons.person_outline),
                      errorText: controller.fieldError('last_name'),
                    ),
                    validator: AuthValidators.requiredText,
                    onChanged: (_) => controller.clearError(),
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _email,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: const Icon(Icons.mail_outline),
                      errorText: controller.fieldError('email'),
                    ),
                    validator: AuthValidators.email,
                    onChanged: (_) => controller.clearError(),
                  ),

                  const SizedBox(height: 20),

                  SigacPasswordField(
                    controller: _password,
                    enabled: !loading,
                    newPassword: true,
                    textInputAction: TextInputAction.next,
                    errorText: controller.fieldError('password'),
                    validator: AuthValidators.password,
                    onChanged: (_) => controller.clearError(),
                  ),

                  const SizedBox(height: 20),

                  SigacPasswordField(
                    controller: _confirmation,
                    labelText: 'Confirmar contraseña',
                    enabled: !loading,
                    newPassword: true,
                    errorText: controller.fieldError('password_confirmation'),
                    validator: (value) =>
                        AuthValidators.confirmPassword(value, _password.text),
                    onChanged: (_) => controller.clearError(),
                    onFieldSubmitted: (_) => _submit(),
                  ),

                  if (controller.error != null) ...[
                    const SizedBox(height: 20),

                    Text(
                      controller.error!,
                      style: TextStyle(color: colors.error),
                    ),
                  ],

                  const SizedBox(height: 32),

                  SigacAuthButton(
                    label: 'Crear cuenta',
                    loading: loading,
                    onPressed: _submit,
                  ),

                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: loading ? null : _goToLogin,
                    child: const Text('¿Ya tienes una cuenta? Inicia sesión'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
