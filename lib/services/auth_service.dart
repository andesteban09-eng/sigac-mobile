import '../models/auth_session.dart';
import '../models/otp_challenge.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api;

  static const _verificationTokenKey = 'verification_token';
  static const _recoveryTokenKey = 'recovery_token';

  AuthService(this._api);

  Future<AuthSession> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final response = await _api.post(
      '/tokens',
      body: {'email': email, 'password': password, 'device_name': deviceName},
    );

    return _api.decodeModel(
      response,
      AuthSession.fromJson,
      expectedStatus: 201,
    );
  }

  Future<User> me(String token) async {
    final response = await _api.get('/me', token: token);

    return _api.decodeModel(response, User.fromJson, key: 'user');
  }

  Future<void> logout(String token) async {
    final response = await _api.delete('/tokens/current', token: token);

    _api.expectStatus(response, expectedStatus: 204);
  }

  Future<void> register({
    required String name,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _postConfirmed(
      '/register',
      body: {
        'name': name,
        'last_name': lastName,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      confirmationKey: 'email_verification_required',
      expectedStatus: 201,
    );
  }

  Future<OtpChallenge> requestEmailVerification({
    required String email,
    required String password,
  }) {
    return _requestChallenge(
      '/email/verification/request',
      body: {'email': email, 'password': password},
      tokenKey: _verificationTokenKey,
    );
  }

  Future<void> verifyEmail({
    required OtpChallenge challenge,
    required String otp,
  }) {
    return _verifyChallenge(
      '/email/verification/verify',
      challenge: challenge,
      otp: otp,
      tokenKey: _verificationTokenKey,
      confirmationKey: 'email_verified',
    );
  }

  Future<OtpChallenge> requestPasswordRecovery({
    required String email,
    OtpChallenge? previousChallenge,
  }) {
    return _requestChallenge(
      '/password/reset/request',
      body: {
        'email': email,
        if (previousChallenge != null)
          ...previousChallenge.binding(tokenKey: _recoveryTokenKey),
      },
      tokenKey: _recoveryTokenKey,
    );
  }

  Future<void> verifyPasswordRecovery({
    required OtpChallenge challenge,
    required String otp,
  }) {
    return _verifyChallenge(
      '/password/reset/verify',
      challenge: challenge,
      otp: otp,
      tokenKey: _recoveryTokenKey,
      confirmationKey: 'otp_verified',
    );
  }

  Future<void> confirmPasswordRecovery({
    required OtpChallenge challenge,
    required String password,
    required String passwordConfirmation,
  }) {
    return _postConfirmed(
      '/password/reset/confirm',
      body: {
        ...challenge.binding(tokenKey: _recoveryTokenKey),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      confirmationKey: 'password_reset',
    );
  }

  Future<OtpChallenge> requestPasswordChange({
    required String token,
    required String currentPassword,
  }) {
    return _requestChallenge(
      '/password/change/request',
      body: {'current_password': currentPassword},
      accessToken: token,
    );
  }

  Future<void> verifyPasswordChange({
    required String token,
    required OtpChallenge challenge,
    required String otp,
  }) {
    return _verifyChallenge(
      '/password/change/verify',
      challenge: challenge,
      otp: otp,
      confirmationKey: 'otp_verified',
      accessToken: token,
    );
  }

  Future<void> confirmPasswordChange({
    required String token,
    required OtpChallenge challenge,
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _postConfirmed(
      '/password/change/confirm',
      body: {
        ...challenge.binding(),
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      confirmationKey: 'password_changed',
      accessToken: token,
    );
  }

  Future<OtpChallenge> _requestChallenge(
    String endpoint, {
    required Map<String, dynamic> body,
    String? tokenKey,
    String? accessToken,
  }) async {
    final response = await _api.post(endpoint, body: body, token: accessToken);

    return _api.decodeModel(
      response,
      (data) => OtpChallenge.fromJson(data, tokenKey: tokenKey),
    );
  }

  Future<void> _verifyChallenge(
    String endpoint, {
    required OtpChallenge challenge,
    required String otp,
    required String confirmationKey,
    String? tokenKey,
    String? accessToken,
  }) {
    return _postConfirmed(
      endpoint,
      body: {
        ...challenge.binding(tokenKey: tokenKey),
        'otp': otp,
      },
      confirmationKey: confirmationKey,
      accessToken: accessToken,
    );
  }

  Future<void> _postConfirmed(
    String endpoint, {
    required Map<String, dynamic> body,
    required String confirmationKey,
    String? accessToken,
    int expectedStatus = 200,
  }) async {
    final response = await _api.post(endpoint, body: body, token: accessToken);

    _api.decodeModel<bool>(response, (data) {
      if (data[confirmationKey] != true) {
        throw const FormatException('Respuesta de autenticación inválida.');
      }

      return true;
    }, expectedStatus: expectedStatus);
  }
}
