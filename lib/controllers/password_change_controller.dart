import '../services/auth_service.dart';
import 'auth_controller.dart';
import 'otp_controller.dart';
import '../models/api_exception.dart';

enum PasswordChangeStep {
  currentPassword,
  verification,
  newPassword,
  completed,
}

class PasswordChangeController extends OtpController {
  final AuthService _authService;
  final AuthController _authController;
  final String _token;

  PasswordChangeController({
    required AuthService authService,
    required AuthController authController,
    required String token,
  }) : this._(authService, authController, token);

  PasswordChangeController._(
    this._authService,
    this._authController,
    this._token,
  );

  PasswordChangeStep _step = PasswordChangeStep.currentPassword;

  bool _verificationUncertain = false;
  bool _confirmationUncertain = false;

  PasswordChangeStep get step => _step;

  bool get verificationUncertain => _verificationUncertain;

  bool get confirmationUncertain => _confirmationUncertain;

  bool get hasActiveSession => _authController.accessToken == _token;

  bool get canRequest =>
      hasActiveSession &&
      resendAvailable &&
      !_confirmationUncertain &&
      (_step == PasswordChangeStep.currentPassword ||
          _step == PasswordChangeStep.verification);

  bool get canResend => canRequest && _step == PasswordChangeStep.verification;

  bool get canVerify =>
      !isDisposed &&
      !isLoading &&
      hasActiveSession &&
      !_verificationUncertain &&
      _step == PasswordChangeStep.verification &&
      hasValidChallenge;

  bool get canConfirm =>
      !isDisposed &&
      !isLoading &&
      hasActiveSession &&
      !_confirmationUncertain &&
      _step == PasswordChangeStep.newPassword &&
      hasValidChallenge;

  Future<bool> requestChange({required String currentPassword}) async {
    if (!canRequest || currentPassword.isEmpty) {
      return false;
    }

    final result = await executeOperation(
      operation: () async {
        final nextChallenge = await _authService.requestPasswordChange(
          token: _token,
          currentPassword: currentPassword,
        );

        if (isDisposed || !hasActiveSession) {
          return;
        }

        acceptChallenge(nextChallenge);

        _verificationUncertain = false;

        _step = PasswordChangeStep.verification;
      },
      onUncertain: () {
        _verificationUncertain = false;

        _step = PasswordChangeStep.verification;

        markRequestUncertain();
      },
    );

    await _checkSession();

    return result && hasActiveSession;
  }

  Future<bool> resend({required String currentPassword}) {
    if (!canResend) {
      return Future.value(false);
    }

    return requestChange(currentPassword: currentPassword);
  }

  Future<bool> verify({required String otp}) async {
    if (!canVerify) {
      return false;
    }

    final currentChallenge = challenge!;

    final result = await executeOperation(
      operation: () async {
        await _authService.verifyPasswordChange(
          token: _token,
          challenge: currentChallenge,
          otp: otp.trim(),
        );

        if (isDisposed || !hasActiveSession) {
          return;
        }

        _step = PasswordChangeStep.newPassword;
      },
      onUncertain: () {
        _verificationUncertain = true;

        setError(
          'No pudimos confirmar la verificación. '
          'Solicita un nuevo código de seguridad.',
        );
      },
    );

    await _checkSession();

    return result && hasActiveSession;
  }

  Future<bool> confirm({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (!canConfirm) {
      return false;
    }

    final currentChallenge = challenge!;

    bool passwordChanged = false;
    bool uncertain = false;

    final result = await executeOperation(
      operation: () async {
        try {
          await _authService.confirmPasswordChange(
            token: _token,
            challenge: currentChallenge,
            currentPassword: currentPassword,
            password: password,
            passwordConfirmation: passwordConfirmation,
          );

          passwordChanged = true;
        } on ApiException catch (exception) {
          uncertain = isUncertain(exception);
          rethrow;
        } catch (_) {
          uncertain = true;
          rethrow;
        }

        if (isDisposed) {
          return;
        }

        clearChallenge();

        _step = PasswordChangeStep.completed;
      },
      onUncertain: () {
        _confirmationUncertain = true;

        clearChallenge();

        setError(
          'No pudimos confirmar el cambio de contraseña. '
          'Inicia sesión nuevamente para comprobar '
          'si tus credenciales fueron actualizadas.',
        );
      },
    );

    if (passwordChanged || uncertain) {
      await _authController.invalidarSesion(
        token: _token,
        eliminarTodasLasCredenciales: true,
        mensaje: passwordChanged
            ? 'Contraseña actualizada correctamente. '
                  'Inicia sesión nuevamente.'
            : 'No pudimos confirmar el cambio de contraseña. '
                  'Intenta acceder con tu nueva contraseña.',
      );

      return passwordChanged;
    }

    await _checkSession();

    return result && _step == PasswordChangeStep.completed;
  }

  Future<void> _checkSession() async {
    if (statusCode == 401 || statusCode == 403) {
      await _authController.invalidarSesion(token: _token);
    }
  }

  void reset() {
    if (isDisposed ||
        isLoading ||
        !hasActiveSession ||
        _confirmationUncertain ||
        _step == PasswordChangeStep.completed) {
      return;
    }

    // Conservar el tiempo de espera si todavía
    // no se permite solicitar otro código.
    if (!resendAvailable) {
      return;
    }

    clearOtpState();

    _verificationUncertain = false;

    _step = PasswordChangeStep.currentPassword;

    notifySafely();
  }
}
