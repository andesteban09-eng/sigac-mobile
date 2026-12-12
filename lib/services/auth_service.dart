import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/auth_session.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api;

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

    if (response.statusCode != 201) {
      throw _exception(response);
    }

    return AuthSession.fromJson(_decode(response));
  }

  Future<User> me(String token) async {
    final response = await _api.get('/me', token: token);

    if (response.statusCode != 200) {
      throw _exception(response);
    }

    final data = _decode(response);

    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout(String token) async {
    final response = await _api.delete('/tokens/current', token: token);

    if (response.statusCode != 204) {
      throw _exception(response);
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  ApiException _exception(http.Response response) {
    Map<String, dynamic> data = {};

    try {
      data = _decode(response);
    } on FormatException {
      // La respuesta no contiene JSON válido.
    } on TypeError {
      // La respuesta no contiene un objeto JSON.
    }

    return ApiException(
      statusCode: response.statusCode,
      message: data['message'] is String
          ? data['message'] as String
          : 'Error de comunicación con el servidor.',
      errors: data['errors'] is Map<String, dynamic>
          ? data['errors'] as Map<String, dynamic>
          : null,
    );
  }
}
