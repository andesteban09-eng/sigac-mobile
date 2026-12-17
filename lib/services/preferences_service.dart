import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  final SharedPreferencesAsync _preferences;

  static const String _themeModeKey = 'appearance_theme_mode';

  static const String _fontSizeKey = 'appearance_font_size';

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

  Future<String?> getThemeMode() {
    return _preferences.getString(_themeModeKey);
  }

  Future<void> setThemeMode(String value) {
    return _preferences.setString(_themeModeKey, value);
  }

  Future<String?> getFontSize() {
    return _preferences.getString(_fontSizeKey);
  }

  Future<void> setFontSize(String value) {
    return _preferences.setString(_fontSizeKey, value);
  }
}
