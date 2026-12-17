import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/auth_session.dart';
import '../models/user.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/preferences_service.dart';
import '../services/biometric_service.dart';
import '../config/app_access_policy.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;
  final StorageService _storageService;
  final PreferencesService _preferencesService;
  final BiometricService _biometricService;
  AuthController({
    required this._authService,
    required this._storageService,
    required this._preferencesService,
    required this._biometricService,
  });
  String? get accessToken => isAuthenticated ? _session?.accessToken : null;

  AuthSession? _session;

  bool _isLoading = false;
  bool _isInitializing = true;
  bool _restorationFailed = false;
  bool _biometricEnabled = false;

  String? _error;
  String? _errorCode;

  String? _profilePromptSessionToken;

  User? get user => _session?.user;

  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  bool get restorationFailed => _restorationFailed;
  bool get biometricEnabled => _biometricEnabled;

  String? get error => _error;
  String? get errorCode => _errorCode;

  bool get requiresEmailVerification => _errorCode == 'EMAIL_NOT_VERIFIED';

  bool get isAuthenticated => _session != null && !_session!.isExpired;

  Future<bool> login({
    required String email,
    required String password,
    required Future<bool> Function() requestBiometricSetup,
  }) async {
    if (_isLoading || isAuthenticated) {
      return false;
    }

    _session = null;
    _error = null;
    _errorCode = null;

    _setLoading(true);

    AuthSession? issuedSession;

    try {
      issuedSession = await _authService.login(
        email: email.trim(),
        password: password,
        deviceName: 'SIGAC Mobile',
      );

      // Verificar si el rol tiene acceso a SIGAC Móvil.
      final canAccessMobile = AppAccessPolicy.canAccessMobile(
        issuedSession.user.rol,
      );

      // Eliminar credenciales locales anteriores.
      await _storageService.deleteSession();

      if (_biometricEnabled) {
        await _storageService.deleteSession(biometric: true);
      }

      await _preferencesService.setBiometricEnabled(false);

      _biometricEnabled = false;

      // Los roles restringidos no almacenan su sesión
      // ni reciben la oferta de configuración biométrica.
      if (!canAccessMobile) {
        _session = issuedSession;

        return true;
      }

      // Solamente los roles permitidos pueden configurar
      // el acceso biométrico.
      bool enableBiometrics = false;

      if (await _biometricService.isAvailable()) {
        enableBiometrics = await requestBiometricSetup();
      }

      await _preferencesService.setBiometricEnabled(enableBiometrics);

      _biometricEnabled = enableBiometrics;

      await _storageService.saveSession(
        token: issuedSession.accessToken,
        expiresAt: issuedSession.expiresAt,
        biometric: enableBiometrics,
      );

      _session = issuedSession;

      return true;
    } on ApiException catch (e) {
      _error = e.message;

      if (issuedSession == null &&
          e.statusCode == 403 &&
          e.code == 'EMAIL_NOT_VERIFIED') {
        _errorCode = e.code;
      }
    } on PlatformException {
      _error = 'No fue posible completar el almacenamiento seguro.';
    } on TimeoutException {
      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      _error = 'No fue posible conectar con SIGAC.';
    } catch (_) {
      _error = 'No fue posible completar el inicio de sesión.';
    } finally {
      if (issuedSession != null && _session == null) {
        try {
          await _authService.logout(issuedSession.accessToken);
        } catch (_) {
          // El token podría permanecer vigente
          // hasta su expiración.
        }
      }

      _setLoading(false);
    }

    return false;
  }

  Future<void> restoreSession() async {
    if (_isLoading || isAuthenticated) {
      return;
    }

    _isInitializing = true;
    _restorationFailed = false;
    _error = null;
    _errorCode = null;

    _setLoading(true);

    try {
      _biometricEnabled = await _preferencesService.isBiometricEnabled();

      // La sesión biométrica requiere una acción
      // explícita del usuario desde el login.
      if (_biometricEnabled) {
        return;
      }

      await _restoreStoredSession(biometric: false);
    } on TimeoutException {
      _restorationFailed = true;
      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      _restorationFailed = true;
      _error = 'Comprueba tu conexión a Internet.';
    } catch (_) {
      _restorationFailed = true;
      _error = 'No fue posible restaurar la sesión.';
    } finally {
      _isInitializing = false;

      _setLoading(false);
    }
  }

  Future<bool> loginWithBiometrics() async {
    if (_isLoading || !_biometricEnabled || isAuthenticated) {
      return false;
    }

    _error = null;
    _errorCode = null;

    _setLoading(true);

    try {
      if (!await _biometricService.isAvailable()) {
        _error =
            'La biometría no está disponible. '
            'Ingresa con tu correo y contraseña.';

        return false;
      }

      return await _restoreStoredSession(biometric: true);
    } on PlatformException {
      _error = 'No se completó la autenticación biométrica.';
    } on TimeoutException {
      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      _error = 'Comprueba tu conexión a Internet.';
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'No fue posible acceder mediante biometría.';
    } finally {
      _setLoading(false);
    }

    return false;
  }

  Future<bool> _restoreStoredSession({required bool biometric}) async {
    final storedSession = await _storageService.readSession(
      biometric: biometric,
    );

    if (storedSession == null) {
      if (biometric) {
        await _clearStoredSession(biometric: true);

        _error =
            'No existe una sesión biométrica. '
            'Ingresa con tus credenciales.';
      }

      return false;
    }

    final token = storedSession['access_token'] as String;

    final expiresAt = DateTime.parse(storedSession['expires_at'] as String);

    if (!DateTime.now().isBefore(expiresAt)) {
      await _clearStoredSession(biometric: biometric);

      _error =
          'Tu sesión ha expirado. '
          'Inicia sesión nuevamente.';

      return false;
    }

    try {
      final user = await _authService.me(token);

      _session = AuthSession(
        tokenType: 'Bearer',
        accessToken: token,
        expiresAt: expiresAt,
        user: user,
      );

      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await _clearStoredSession(biometric: biometric);

        _error =
            'Tu sesión ya no es válida. '
            'Inicia sesión nuevamente.';

        return false;
      }

      rethrow;
    }
  }

  Future<bool> logout() async {
    if (_isLoading || _session == null) {
      return false;
    }

    _error = null;
    _errorCode = null;

    _setLoading(true);

    try {
      try {
        await _authService.logout(_session!.accessToken);
      } on ApiException catch (e) {
        if (e.statusCode != 401) {
          rethrow;
        }
      }

      // El token ya fue revocado.
      _session = null;

      await _clearStoredSession(biometric: _biometricEnabled);

      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } on TimeoutException {
      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      _error = 'Comprueba tu conexión a Internet.';
    } catch (_) {
      _error = 'No fue posible completar el cierre de sesión.';
    } finally {
      _setLoading(false);
    }

    return false;
  }

  Future<void> _clearStoredSession({required bool biometric}) async {
    _session = null;
    _profilePromptSessionToken = null;

    await _storageService.deleteSession(biometric: biometric);

    await _preferencesService.setBiometricEnabled(false);

    _biometricEnabled = false;
  }

  void clearError() {
    if (_error != null || _errorCode != null) {
      _error = null;
      _errorCode = null;

      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;

    notifyListeners();
  }

  Future<void> invalidarSesion({
    required String token,
    String mensaje = 'Tu sesión ya no es válida. Inicia sesión nuevamente.',
    bool eliminarTodasLasCredenciales = false,
  }) async {
    if (_session?.accessToken != token || _isLoading) {
      return;
    }

    _session = null;
    _profilePromptSessionToken = null;

    _error = mensaje;
    _errorCode = null;

    _setLoading(true);

    try {
      if (eliminarTodasLasCredenciales) {
        _biometricEnabled = false;

        await Future.wait<void>([
          _storageService.deleteAllSessions(),
          _preferencesService.setBiometricEnabled(false),
        ]);
      } else {
        await _clearStoredSession(biometric: _biometricEnabled);
      }
    } catch (_) {
      _error =
          'La sesión terminó, pero no fue posible '
          'limpiar completamente las credenciales locales.';
    } finally {
      _setLoading(false);
    }
  }

  bool actualizarUsuario({required String token, required User usuario}) {
    final session = _session;

    if (session == null ||
        session.isExpired ||
        _isLoading ||
        session.accessToken != token ||
        session.user.id != usuario.id ||
        session.user.rol != usuario.rol ||
        session.user.email != usuario.email) {
      return false;
    }

    _session = session.withUser(usuario);

    notifyListeners();

    return true;
  }

  bool consumirSolicitudCompletarPerfil({required String token}) {
    if (!isAuthenticated ||
        accessToken != token ||
        user?.rol != 'paciente' ||
        _profilePromptSessionToken == token) {
      return false;
    }

    _profilePromptSessionToken = token;

    return true;
  }
}
