import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final FlutterSecureStorage _storage;
  final FlutterSecureStorage _biometricStorage;

  StorageService({
    FlutterSecureStorage? storage,
    FlutterSecureStorage? biometricStorage,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _biometricStorage =
           biometricStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions.biometric(
               storageNamespace: 'sigac_biometric',

               enforceBiometrics: true,

               requireBiometricsPerOperation: true,

               biometricType: AndroidBiometricType.strongBiometricOnly,

               resetOnError: false,

               migrateOnAlgorithmChange: false,

               biometricPromptTitle: 'Acceder a SIGAC',

               biometricPromptSubtitle: 'Verifica tu identidad',

               biometricPromptNegativeButton: 'Cancelar',
             ),

             iOptions: IOSOptions(
               accountName: 'sigac_biometric',

               accessibility: KeychainAccessibility.passcode,

               synchronizable: false,

               accessControlFlags: [AccessControlFlag.biometryCurrentSet],
             ),
           );

  static const String _sessionKey = 'auth_session';

  FlutterSecureStorage _selectStorage(bool biometric) {
    return biometric ? _biometricStorage : _storage;
  }

  Future<void> saveSession({
    required String token,
    required DateTime expiresAt,
    bool biometric = false,
  }) async {
    final data = jsonEncode({
      'access_token': token,
      'expires_at': expiresAt.toUtc().toIso8601String(),
    });

    await _selectStorage(biometric).write(key: _sessionKey, value: data);
  }

  Future<Map<String, dynamic>?> readSession({bool biometric = false}) async {
    final data = await _selectStorage(biometric).read(key: _sessionKey);

    if (data == null) {
      return null;
    }

    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> deleteSession({bool biometric = false}) async {
    await _selectStorage(biometric).delete(key: _sessionKey);
  }

  Future<void> deleteAllSessions() async {
    await Future.wait<void>([deleteSession(), deleteSession(biometric: true)]);
  }
}
