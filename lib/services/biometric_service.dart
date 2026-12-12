import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _authentication;

  BiometricService({LocalAuthentication? authentication})
    : _authentication = authentication ?? LocalAuthentication();

  Future<bool> isAvailable() async {
    final supported = await _authentication.canCheckBiometrics;

    if (!supported) {
      return false;
    }

    final biometrics = await _authentication.getAvailableBiometrics();

    return biometrics.isNotEmpty;
  }

  Future<List<BiometricType>> getAvailableTypes() {
    return _authentication.getAvailableBiometrics();
  }

  Future<bool> authenticate() async {
    return _authentication.authenticate(
      localizedReason: 'Verifica tu identidad para acceder a SIGAC.',
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    );
  }
}
