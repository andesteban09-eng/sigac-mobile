import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  final SharedPreferencesAsync _preferences;

  PreferencesService({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _onboardingKey = 'onboarding_completed';

  static const String _biometricKey = 'biometric_enabled';

  Future<bool> isOnboardingCompleted() async {
    return await _preferences.getBool(_onboardingKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    await _preferences.setBool(_onboardingKey, true);
  }

  Future<bool> isBiometricEnabled() async {
    return await _preferences.getBool(_biometricKey) ?? false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _preferences.setBool(_biometricKey, enabled);
  }
}
