import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/api_exception.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String endpoint) {
    return Uri.parse('${ApiConfig.baseUrl}$endpoint');
  }

  Map<String, String> _headers({String? token}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> get(String endpoint, {String? token}) {
    return _client
        .get(_uri(endpoint), headers: _headers(token: token))
        .timeout(ApiConfig.timeout);
  }

  Future<http.Response> post(
    String endpoint, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    return _client
        .post(
          _uri(endpoint),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
  }

  Future<http.Response> patch(
    String endpoint, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    return _client
        .patch(
          _uri(endpoint),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
  }

  Future<http.Response> put(
    String endpoint, {
    required Map<String, dynamic> body,
    String? token,
  }) {
    return _client
        .put(
          _uri(endpoint),
          headers: _headers(token: token),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);
  }

  Future<http.Response> delete(String endpoint, {String? token}) {
    return _client
        .delete(_uri(endpoint), headers: _headers(token: token))
        .timeout(ApiConfig.timeout);
  }

  Map<String, dynamic> decodeResponse(
    http.Response response, {
    int expectedStatus = 200,
  }) {
    Map<String, dynamic>? data;

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } on FormatException {
      // El servidor no devolvió un objeto JSON válido.
    }

    if (response.statusCode != expectedStatus) {
      final message = data?['message'];
      final code = data?['code'];
      final errors = data?['errors'];

      throw ApiException(
        statusCode: response.statusCode,
        message: response.statusCode >= 500
            ? 'Ocurrió un error en el servidor.'
            : message is String
            ? message
            : 'No fue posible completar la solicitud.',
        code: code is String ? code : null,
        errors: errors is Map<String, dynamic> ? errors : null,
      );
    }

    if (data == null) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'El servidor devolvió una respuesta inválida.',
        code: 'INVALID_RESPONSE',
      );
    }

    return data;
  }

  T decodeModel<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson, {
    int expectedStatus = 200,
    String? key,
  }) {
    final data = decodeResponse(response, expectedStatus: expectedStatus);

    try {
      final payload = key == null ? data : data[key];

      return fromJson(payload as Map<String, dynamic>);
    } on TypeError {
      throw _invalidModel(response.statusCode);
    } on FormatException {
      throw _invalidModel(response.statusCode);
    } on ArgumentError {
      throw _invalidModel(response.statusCode);
    } on StateError {
      throw _invalidModel(response.statusCode);
    }
  }

  ApiException _invalidModel(int statusCode) {
    return ApiException(
      statusCode: statusCode,
      message: 'El servidor devolvió datos inválidos.',
      code: 'INVALID_RESPONSE',
    );
  }

  void close() {
    _client.close();
  }

  void expectStatus(http.Response response, {required int expectedStatus}) {
    if (response.statusCode == expectedStatus) {
      return;
    }

    decodeResponse(response, expectedStatus: expectedStatus);
  }

  List<T> decodeList<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson, {
    required String key,
    int expectedStatus = 200,
  }) {
    return decodeModel<List<T>>(response, (data) {
      final items = data[key] as List;

      return List<T>.unmodifiable(
        items.map((item) => fromJson(item as Map<String, dynamic>)),
      );
    }, expectedStatus: expectedStatus);
  }
}
