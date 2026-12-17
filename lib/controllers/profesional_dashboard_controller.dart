import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/profesional_dashboard.dart';
import '../services/profesional_dashboard_service.dart';

class ProfesionalDashboardController extends ChangeNotifier {
  final ProfesionalDashboardService _service;

  ProfesionalDashboardController(this._service);

  ProfesionalDashboard? _dashboard;

  bool _isLoading = false;
  String? _error;
  int? _statusCode;

  bool _disposed = false;
  int _requestId = 0;

  ProfesionalDashboard? get dashboard => _dashboard;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int? get statusCode => _statusCode;

  Future<void> cargar({required String token}) async {
    if (_isLoading || _disposed) return;

    final requestId = ++_requestId;

    _isLoading = true;
    _error = null;
    _statusCode = null;

    notifyListeners();

    try {
      final resultado = await _service.consultar(token: token);

      if (_disposed || requestId != _requestId) {
        return;
      }

      _dashboard = resultado;
    } on ApiException catch (e) {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _statusCode = e.statusCode;
      _error = e.message;

      if (e.statusCode == 401 || e.statusCode == 403) {
        _dashboard = null;
      }
    } on TimeoutException {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _error = 'No fue posible conectar con SIGAC.';
    } catch (_) {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _error = 'Ocurrió un error al consultar el panel profesional.';
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;

        notifyListeners();
      }
    }
  }

  void limpiar() {
    if (_disposed) return;

    _requestId++;

    _dashboard = null;
    _error = null;
    _statusCode = null;
    _isLoading = false;

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    _requestId++;

    super.dispose();
  }
}
