import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../config/app_colors.dart';
import '../controllers/otp_controller.dart';
import '../utils/auth_validators.dart';

import 'sigac_auth_button.dart';

class SigacOtpForm extends StatefulWidget {
  final OtpController controller;

  final String title;
  final String description;
  final String email;
  final String verifyLabel;

  final bool canVerify;
  final bool canResend;

  final String? uncertaintyMessage;

  final Future<bool> Function(String otp) onVerify;
  final VoidCallback onResend;

  const SigacOtpForm({
    super.key,
    required this.controller,
    required this.title,
    required this.description,
    required this.email,
    required this.verifyLabel,
    required this.canVerify,
    required this.canResend,
    required this.onVerify,
    required this.onResend,
    this.uncertaintyMessage,
  });

  @override
  State<SigacOtpForm> createState() => _SigacOtpFormState();
}

class _SigacOtpFormState extends State<SigacOtpForm> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  OtpController get controller => widget.controller;

  @override
  void dispose() {
    _otp.dispose();

    super.dispose();
  }

  Future<void> _verify() async {
    if (!widget.canVerify ||
        controller.isLoading ||
        !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await widget.onVerify(_otp.text);

    if (mounted && success) {
      _otp.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.mark_email_unread_outlined,
            size: 64,
            color: colors.primary,
          ),

          const SizedBox(height: 24),

          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.headingFor(context),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            widget.description,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 12),

          Text(
            widget.email,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 28),

          TextFormField(
            controller: _otp,
            enabled: widget.canVerify && !controller.isLoading,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontSize: 28,
              letterSpacing: 8,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              hintText: '000000',
              counterText: '',
              errorText: controller.fieldError('otp'),
            ),
            validator: AuthValidators.otp,
            onChanged: (_) => controller.clearError(),
            onFieldSubmitted: (_) => _verify(),
          ),

          const SizedBox(height: 16),

          SigacOtpDeadline(controller: controller),

          SigacOtpError(message: controller.error),

          if (widget.uncertaintyMessage != null) ...[
            const SizedBox(height: 16),

            Text(
              widget.uncertaintyMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.warningFor(context)),
            ),
          ],

          const SizedBox(height: 28),

          SigacAuthButton(
            label: widget.verifyLabel,
            loading: controller.isLoading,
            onPressed: widget.canVerify ? _verify : null,
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: widget.canResend && !controller.isLoading
                ? widget.onResend
                : null,
            child: Text(
              controller.resendRemainingSeconds > 0
                  ? 'Reenviar en '
                        '${controller.resendRemainingSeconds} s'
                  : 'Reenviar código',
            ),
          ),
        ],
      ),
    );
  }
}

class SigacOtpDeadline extends StatelessWidget {
  final OtpController controller;

  const SigacOtpDeadline({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final seconds = controller.remainingSeconds;

    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');

    final remainder = (seconds % 60).toString().padLeft(2, '0');

    final expired = seconds == 0;

    return Text(
      controller.challenge == null
          ? 'Solicita un nuevo código de seguridad.'
          : expired
          ? 'La autorización ha expirado.'
          : 'Expira en $minutes:$remainder',
      textAlign: TextAlign.center,
      style: TextStyle(color: expired ? colors.error : colors.onSurfaceVariant),
    );
  }
}

class SigacOtpError extends StatelessWidget {
  final String? message;

  const SigacOtpError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Text(message!, style: TextStyle(color: colors.error)),
    );
  }
}

class SigacOtpSuccess extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onContinue;

  const SigacOtpSuccess({
    super.key,
    required this.title,
    required this.description,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 88,
          color: AppColors.successFor(context),
        ),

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

        const SizedBox(height: 16),

        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 32),

        SigacAuthButton(label: 'Iniciar sesión', onPressed: onContinue),
      ],
    );
  }
}
