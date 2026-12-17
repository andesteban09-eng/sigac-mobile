import 'package:material_ui/material_ui.dart';

class SigacPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final bool enabled;
  final bool newPassword;
  final String? errorText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction textInputAction;

  const SigacPasswordField({
    super.key,
    required this.controller,
    this.labelText = 'Contraseña',
    this.enabled = true,
    this.newPassword = false,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.textInputAction = TextInputAction.done,
  });

  @override
  State<SigacPasswordField> createState() => _SigacPasswordFieldState();
}

class _SigacPasswordFieldState extends State<SigacPasswordField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _obscurePassword,
      textInputAction: widget.textInputAction,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ],
      decoration: InputDecoration(
        labelText: widget.labelText,
        errorText: widget.errorText,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscurePassword
              ? 'Mostrar contraseña'
              : 'Ocultar contraseña',
          onPressed: widget.enabled
              ? () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                }
              : null,
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
        ),
      ),
      validator:
          widget.validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Ingresa tu contraseña.';
            }

            return null;
          },
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
    );
  }
}
