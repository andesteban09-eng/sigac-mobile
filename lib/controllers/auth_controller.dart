import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/auth_session.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;
  final StorageService _storageService;

  AuthController({
    required AuthService authService,
    required StorageService storageService,
  }) : _authService = authService,
       _storageService = storageService;

  AuthSession? _session;
  bool _isLoading = false;
  String? _error;

  User? get user => _session?.user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isAuthenticated => _session != null && !_session!.isExpired;

  Future<bool> login({required String email, required String password}) async {
    if (_isLoading || _session != null) {
      return false;
    }

    _setLoading(true);
    _error = null;

    AuthSession? issuedSession;

    try {
      issuedSession = await _authService.login(
        email: email.trim(),
        password: password,
        deviceName: 'SIGAC Mobile',
      );

      await _storageService.saveSession(
        token: issuedSession.accessToken,
        expiresAt: issuedSession.expiresAt,
      );

      _session = issuedSession;

      return true;
    } on ApiException catch (e) {
      _error = e.message;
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
          // No fue posible revocar el token emitido.
        }

        try {
          await _storageService.deleteSession();
        } catch (_) {
          // No fue posible limpiar el almacenamiento.
        }
      }

      _setLoading(false);
    }

    return false;
  }

  Future<bool> logout() async {
    if (_isLoading || _session == null) {
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      try {
        await _authService.logout(_session!.accessToken);
      } on ApiException catch (e) {
        if (e.statusCode != 401) {
          rethrow;
        }
      }

      await _storageService.deleteSession();

      _session = null;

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

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
