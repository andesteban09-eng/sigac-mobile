import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _authentication;

  BiometricService({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  Future<bool> isAvailable() async {
    if (!await _authentication.canCheckBiometrics) {
      return false;
    }

    final types = await _authentication.getAvailableBiometrics();

    if (defaultTargetPlatform == TargetPlatform.android) {
      return types.contains(BiometricType.strong);
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return types.contains(BiometricType.face) ||
          types.contains(BiometricType.fingerprint) ||
          types.contains(BiometricType.strong);
    }

    return false;
  }

  Future<List<BiometricType>> getAvailableTypes() {
    return _authentication.getAvailableBiometrics();
  }

  Future<bool> authenticate() {
    return _authentication.authenticate(
      localizedReason: 'Verifica tu identidad para acceder a SIGAC.',
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    );
  }
}
