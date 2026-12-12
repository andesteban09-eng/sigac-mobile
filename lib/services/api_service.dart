import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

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

  Future<http.Response> delete(String endpoint, {String? token}) {
    return _client
        .delete(_uri(endpoint), headers: _headers(token: token))
        .timeout(ApiConfig.timeout);
  }

  void close() {
    _client.close();
  }
}
