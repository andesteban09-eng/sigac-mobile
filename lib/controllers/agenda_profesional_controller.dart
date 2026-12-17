import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/agenda_profesional.dart';
import '../models/api_exception.dart';
import '../models/cita_profesional.dart';
import '../services/agenda_profesional_service.dart';

class AgendaProfesionalController extends ChangeNotifier {
  final AgendaProfesionalService _service;

  AgendaProfesionalController(this._service);

  AgendaProfesional? _agenda;

  bool _isLoading = false;
  bool _disposed = false;

  String? _error;
  int? _statusCode;

  int _requestId = 0;

  AgendaProfesional? get agenda => _agenda;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int? get statusCode => _statusCode;

  List<CitaProfesional> get citas => _agenda?.citas ?? const [];

  bool get perfilActivo => _agenda?.perfilActivo ?? false;

  bool get puedeAtender => _agenda?.puedeAtender ?? false;

  String? get estadoOperativo => _agenda?.estadoOperativo;

  String? _desdeConsultado;
  String? _hastaConsultado;

  Future<void> cargar({
    required String token,
    required String desde,
    required String hasta,
  }) async {
    if (_disposed) return;
    _desdeConsultado = desde;
    _hastaConsultado = hasta;
    final requestId = ++_requestId;

    _agenda = null;
    _isLoading = true;
    _error = null;
    _statusCode = null;

    notifyListeners();

    try {
      final resultado = await _service.consultar(
        token: token,
        desde: desde,
        hasta: hasta,
      );

      if (!_peticionVigente(requestId)) return;

      _agenda = resultado;
      _statusCode = 200;
    } on ApiException catch (exception) {
      if (!_peticionVigente(requestId)) return;

      _error = exception.message;
      _statusCode = exception.statusCode;
    } on TimeoutException {
      if (!_peticionVigente(requestId)) return;

      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      if (!_peticionVigente(requestId)) return;

      _error = 'No fue posible conectar con SIGAC.';
    } catch (_) {
      if (!_peticionVigente(requestId)) return;

      _error = 'Ocurrió un error al consultar la agenda.';
    } finally {
      if (_peticionVigente(requestId)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> actualizar({required String token}) async {
    final desde = _desdeConsultado;
    final hasta = _hastaConsultado;

    if (_disposed || desde == null || hasta == null) {
      return;
    }

    await cargar(token: token, desde: desde, hasta: hasta);
  }

  bool _peticionVigente(int requestId) {
    return !_disposed && requestId == _requestId;
  }

  void limpiar() {
    if (_disposed) return;

    _requestId++;

    _agenda = null;
    _isLoading = false;
    _error = null;
    _statusCode = null;
    _desdeConsultado = null;
    _hastaConsultado = null;

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;

    super.dispose();
  }
}
