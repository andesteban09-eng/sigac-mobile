import '../services/auth_service.dart';
import 'otp_controller.dart';

enum RegistrationStep {
  registration,
  requestVerification,
  verification,
  completed,
}

class RegistrationController extends OtpController {
  final AuthService _authService;

  RegistrationController(this._authService);

  RegistrationStep _step = RegistrationStep.registration;

  String _email = '';

  bool _registrationUncertain = false;
  bool _verificationUncertain = false;

  RegistrationStep get step => _step;

  String get email => _email;

  bool get registrationUncertain => _registrationUncertain;

  bool get verificationUncertain => _verificationUncertain;

  bool get canResend =>
      resendAvailable &&
      (_step == RegistrationStep.verification ||
          _step == RegistrationStep.requestVerification);

  bool get canVerify =>
      !isDisposed &&
      !isLoading &&
      !_verificationUncertain &&
      _step == RegistrationStep.verification &&
      hasValidChallenge;

  Future<bool> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    if (isDisposed ||
        isLoading ||
        _registrationUncertain ||
        _step != RegistrationStep.registration) {
      return Future.value(false);
    }

    _email = email.trim().toLowerCase();

    return executeOperation(
      operation: () async {
        await _authService.register(
          name: name.trim(),
          lastName: lastName.trim(),
          email: _email,
          password: password,
          passwordConfirmation: passwordConfirmation,
        );

        if (isDisposed) {
          return;
        }

        _step = RegistrationStep.requestVerification;
      },
      onUncertain: _markRegistrationUncertain,
    );
  }

  void startVerification({required String email}) {
    if (isDisposed || isLoading) {
      return;
    }

    _clearState();

    _email = email.trim().toLowerCase();

    _step = RegistrationStep.requestVerification;

    notifySafely();
  }

  Future<bool> requestVerification({required String password}) {
    if (!canResend || _email.isEmpty) {
      return Future.value(false);
    }

    return executeOperation(
      operation: () async {
        final challenge = await _authService.requestEmailVerification(
          email: _email,
          password: password,
        );

        if (isDisposed) {
          return;
        }

        acceptChallenge(challenge);

        _verificationUncertain = false;
        _step = RegistrationStep.verification;
      },
      onUncertain: () {
        _verificationUncertain = false;
        _step = RegistrationStep.requestVerification;

        markRequestUncertain();
      },
    );
  }

  Future<bool> verify({required String otp}) {
    if (!canVerify) {
      return Future.value(false);
    }

    final currentChallenge = challenge!;

    return executeOperation(
      operation: () async {
        await _authService.verifyEmail(
          challenge: currentChallenge,
          otp: otp.trim(),
        );

        if (isDisposed) {
          return;
        }

        clearChallenge();

        _step = RegistrationStep.completed;
      },
      onUncertain: () {
        _verificationUncertain = true;

        setError(
          'No pudimos confirmar la verificación. '
          'Intenta iniciar sesión para comprobar '
          'si tu correo ya fue verificado.',
        );
      },
    );
  }

  void _markRegistrationUncertain() {
    _registrationUncertain = true;

    _step = RegistrationStep.requestVerification;

    setError(
      'No pudimos confirmar el registro. '
      'Intenta solicitar la verificación de tu '
      'correo antes de registrarte nuevamente.',
    );
  }

  void _clearState() {
    clearOtpState();

    _email = '';

    _registrationUncertain = false;
    _verificationUncertain = false;

    _step = RegistrationStep.registration;
  }

  void reset() {
    if (isDisposed || isLoading) {
      return;
    }

    _clearState();

    notifySafely();
  }
}
