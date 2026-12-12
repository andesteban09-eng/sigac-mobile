import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final FlutterSecureStorage _storage;

  StorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _sessionKey = 'auth_session';

  Future<void> saveSession({
    required String token,
    required DateTime expiresAt,
  }) async {
    final data = jsonEncode({
      'access_token': token,
      'expires_at': expiresAt.toUtc().toIso8601String(),
    });

    await _storage.write(key: _sessionKey, value: data);
  }

  Future<Map<String, dynamic>?> readSession() async {
    final data = await _storage.read(key: _sessionKey);

    if (data == null) {
      return null;
    }

    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> deleteSession() async {
    await _storage.delete(key: _sessionKey);
  }
}
