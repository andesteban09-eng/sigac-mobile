import 'package:material_ui/material_ui.dart';

import '../../widgets/biometric_setup_dialog.dart';
import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';

class LoginView extends StatefulWidget {
  final AuthController controller;

  const LoginView({super.key, required this.controller});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await widget.controller.login(
      email: _emailController.text,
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
    }
  }

  Future<void> _submitBiometric() async {
    FocusScope.of(context).unfocus();

    await widget.controller.loginWithBiometrics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyMedium,

      body: Container(
        decoration: const BoxDecoration(color: AppColors.white),

        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),

                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 48
                        ? constraints.maxHeight - 48
                        : 0,
                  ),

                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),

                      child: ListenableBuilder(
                        listenable: widget.controller,

                        builder: (context, child) {
                          final loading = widget.controller.isLoading;

                          return Form(
                            key: _formKey,

                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,

                              children: [
                                Image.asset(
                                  'assets/images/logo-SIGAC.png',
                                  height: 110,
                                  fit: BoxFit.contain,
                                ),

                                const SizedBox(height: 48),

                                const Text(
                                  'Iniciar sesión',
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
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

                                  onChanged: (_) {
                                    widget.controller.clearError();
                                  },

                                  validator: (value) {
                                    final email = value?.trim() ?? '';

                                    if (email.isEmpty) {
                                      return 'Ingresa tu correo.';
                                    }

                                    if (!email.contains('@')) {
                                      return 'Ingresa un correo válido.';
                                    }

                                    return null;
                                  },
                                ),

                                const SizedBox(height: 20),

                                TextFormField(
                                  controller: _passwordController,
                                  enabled: !loading,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  autofillHints: const [AutofillHints.password],

                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',

                                    prefixIcon: const Icon(Icons.lock_outline),

                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Mostrar contraseña'
                                          : 'Ocultar contraseña',

                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },

                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                    ),
                                  ),

                                  onChanged: (_) {
                                    widget.controller.clearError();
                                  },

                                  onFieldSubmitted: (_) {
                                    if (!loading) {
                                      _submit();
                                    }
                                  },

                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Ingresa tu contraseña.';
                                    }

                                    return null;
                                  },
                                ),

                                if (widget.controller.error != null) ...[
                                  const SizedBox(height: 20),

                                  Text(
                                    widget.controller.error!,
                                    style: const TextStyle(
                                      color: AppColors.danger,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 32),

                                FilledButton(
                                  onPressed: loading ? null : _submit,

                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(
                                      double.infinity,
                                      52,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),

                                  child: loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Iniciar sesión'),
                                ),

                                const SizedBox(height: 14),
                                if (widget.controller.biometricEnabled) ...[
                                  const SizedBox(height: 24),

                                  const Row(
                                    children: [
                                      Expanded(child: Divider()),

                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),

                                        child: Text(
                                          'o accede con',

                                          style: TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),

                                      Expanded(child: Divider()),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  Center(
                                    child: Column(
                                      children: [
                                        IconButton(
                                          tooltip: 'Acceso biométrico',

                                          onPressed: loading
                                              ? null
                                              : _submitBiometric,

                                          style: IconButton.styleFrom(
                                            foregroundColor: AppColors.navy,

                                            minimumSize: const Size(64, 64),

                                            side: const BorderSide(
                                              color: AppColors.border,
                                            ),

                                            shape: const CircleBorder(),
                                          ),

                                          icon: const Icon(
                                            Icons.fingerprint,
                                            size: 38,
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        const Text(
                                          'Acceso biométrico',

                                          style: TextStyle(
                                            color: AppColors.navy,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 12),
                                ],

                                OutlinedButton(
                                  onPressed: null,

                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.navy,

                                    backgroundColor: AppColors.white.withValues(
                                      alpha: 0.45,
                                    ),

                                    disabledForegroundColor: AppColors.navy
                                        .withValues(alpha: 0.5),

                                    side: const BorderSide(
                                      color: AppColors.navy,
                                    ),

                                    minimumSize: const Size(
                                      double.infinity,
                                      52,
                                    ),

                                    shape: const StadiumBorder(),
                                  ),

                                  child: const Text('Registrarme'),
                                ),

                                const SizedBox(height: 12),

                                const TextButton(
                                  onPressed: null,
                                  child: Text('Olvidé mi contraseña'),
                                ),

                                const SizedBox(height: 48),

                                const Text(
                                  'Versión 0.1.0',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
