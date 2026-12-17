import '../services/auth_service.dart';
import 'otp_controller.dart';

enum PasswordRecoveryStep {
  identification,
  verification,
  newPassword,
  completed,
}

class PasswordRecoveryController extends OtpController {
  final AuthService _authService;

  PasswordRecoveryController(this._authService);

  PasswordRecoveryStep _step = PasswordRecoveryStep.identification;

  String _email = '';

  bool _verificationUncertain = false;
  bool _confirmationUncertain = false;

  PasswordRecoveryStep get step => _step;

  String get email => _email;

  bool get verificationUncertain => _verificationUncertain;

  bool get confirmationUncertain => _confirmationUncertain;

  bool get canRequest =>
      resendAvailable &&
      !_confirmationUncertain &&
      (_step == PasswordRecoveryStep.identification ||
          _step == PasswordRecoveryStep.verification);

  bool get canResend => canRequest && _email.isNotEmpty;

  bool get canVerify =>
      !isDisposed &&
      !isLoading &&
      !_verificationUncertain &&
      _step == PasswordRecoveryStep.verification &&
      hasValidChallenge;

  bool get canConfirm =>
      !isDisposed &&
      !isLoading &&
      !_confirmationUncertain &&
      _step == PasswordRecoveryStep.newPassword &&
      hasValidChallenge;

  Future<bool> requestRecovery({required String email}) {
    if (!canRequest) {
      return Future.value(false);
    }

    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      return Future.value(false);
    }

    if (_step == PasswordRecoveryStep.verification &&
        normalizedEmail != _email) {
      return Future.value(false);
    }

    final previousChallenge = normalizedEmail == _email ? challenge : null;

    _email = normalizedEmail;

    return executeOperation(
      operation: () async {
        final nextChallenge = await _authService.requestPasswordRecovery(
          email: _email,
          previousChallenge: previousChallenge,
        );

        if (isDisposed) {
          return;
        }

        acceptChallenge(nextChallenge);

        _verificationUncertain = false;

        _step = PasswordRecoveryStep.verification;
      },
      onUncertain: () {
        _verificationUncertain = false;

        _step = PasswordRecoveryStep.verification;

        markRequestUncertain();
      },
    );
  }

  Future<bool> resend() {
    if (!canResend) {
      return Future.value(false);
    }

    return requestRecovery(email: _email);
  }

  Future<bool> verify({required String otp}) {
    if (!canVerify) {
      return Future.value(false);
    }

    final currentChallenge = challenge!;

    return executeOperation(
      operation: () async {
        await _authService.verifyPasswordRecovery(
          challenge: currentChallenge,
          otp: otp.trim(),
        );

        if (isDisposed) {
          return;
        }

        _step = PasswordRecoveryStep.newPassword;
      },
      onUncertain: () {
        _verificationUncertain = true;

        setError(
          'No pudimos confirmar la verificación. '
          'Solicita un nuevo código de seguridad.',
        );
      },
    );
  }

  Future<bool> confirm({
    required String password,
    required String passwordConfirmation,
  }) {
    if (!canConfirm) {
      return Future.value(false);
    }

    final currentChallenge = challenge!;

    return executeOperation(
      operation: () async {
        await _authService.confirmPasswordRecovery(
          challenge: currentChallenge,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );

        if (isDisposed) {
          return;
        }

        clearChallenge();

        _step = PasswordRecoveryStep.completed;
      },
      onUncertain: () {
        _confirmationUncertain = true;

        clearChallenge();

        setError(
          'No pudimos confirmar el cambio de contraseña. '
          'Intenta iniciar sesión con la nueva contraseña '
          'antes de comenzar otra recuperación.',
        );
      },
    );
  }

  void reset() {
    if (isDisposed || isLoading) {
      return;
    }

    clearOtpState();

    _email = '';

    _verificationUncertain = false;
    _confirmationUncertain = false;

    _step = PasswordRecoveryStep.identification;

    notifySafely();
  }
}
