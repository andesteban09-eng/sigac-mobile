import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/document_type.dart';
import '../models/profile.dart';

import '../services/profile_service.dart';

class ProfileController extends ChangeNotifier {
  final ProfileService _service;

  ProfileController(this._service);

  Profile? _profile;

  List<DocumentType> _documentTypes = const [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;
  bool _resultadoIncierto = false;

  String? _error;
  String? _errorCode;
  int? _statusCode;

  Map<String, dynamic> _errors = {};

  int _requestId = 0;

  String? _sessionToken;

  Profile? get profile => _profile;

  List<DocumentType> get documentTypes => _documentTypes;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get isBusy => _isLoading || _isSaving;

  bool get resultadoIncierto => _resultadoIncierto;

  String? get error => _error;

  String? get errorCode => _errorCode;

  int? get statusCode => _statusCode;

  bool get perfilCompleto => _profile?.perfilCompleto ?? false;

  bool get puedeGuardar =>
      !isBusy &&
      !_resultadoIncierto &&
      (_profile?.puedeEditar ?? false) &&
      (!(_profile?.puedeEditarDocumento ?? false) || _documentTypes.isNotEmpty);

  String? fieldError(String field) {
    final value = _errors[field];

    if (value is List && value.isNotEmpty) {
      return value.first.toString();
    }

    if (value is String) {
      return value;
    }

    return null;
  }

  Future<bool> cargar({required String token}) async {
    if (_disposed) return false;

    _prepararSesion(token);

    if (isBusy) return false;

    final requestId = ++_requestId;

    _isLoading = true;

    _limpiarErrores();

    _notificar();

    try {
      final profile = await _service.consultar(token: token);

      if (!_vigente(requestId, token)) {
        return false;
      }

      _profile = profile;

      // Una consulta exitosa permite conocer
      // nuevamente el estado persistido.
      _resultadoIncierto = false;

      if (_documentTypes.isEmpty) {
        final types = await _service.consultarTiposDocumento(token: token);

        if (!_vigente(requestId, token)) {
          return false;
        }

        _documentTypes = types;
      }

      return true;
    } catch (e) {
      if (_vigente(requestId, token)) {
        _procesarError(e);
      }

      return false;
    } finally {
      if (_vigente(requestId, token)) {
        _isLoading = false;

        _notificar();
      }
    }
  }

  Future<Profile?> guardar({
    required String token,
    required String name,
    required String lastName,
    required String telefono,
    String? tipoDocumento,
    String? numeroDocumento,
    String? ciudad,
    String? direccion,
  }) async {
    if (_disposed || _sessionToken != token) {
      return null;
    }

    final current = _profile;

    if (!puedeGuardar || current == null) {
      return null;
    }

    final data = <String, dynamic>{
      'name': name.trim(),
      'last_name': lastName.trim(),
      'telefono': telefono.trim(),

      if (current.esPaciente) ...{
        'ciudad': ciudad?.trim(),
        'direccion': direccion?.trim(),
      },

      if (current.puedeEditarDocumento) ...{
        'tipodoc': tipoDocumento,
        'numdoc': numeroDocumento?.trim(),
      },
    };

    final requestId = ++_requestId;

    _isSaving = true;

    _limpiarErrores();

    _notificar();

    try {
      final updated = await _service.actualizar(token: token, data: data);

      if (!_vigente(requestId, token)) {
        return null;
      }

      if (updated.user.id != current.user.id ||
          updated.user.rol != current.user.rol) {
        throw const FormatException(
          'El perfil recibido no corresponde al usuario.',
        );
      }

      _profile = updated;

      return updated;
    } catch (e) {
      if (!_vigente(requestId, token)) {
        return null;
      }

      _procesarError(e);

      if (_esResultadoIncierto(e)) {
        _resultadoIncierto = true;

        _error =
            'No fue posible confirmar si los cambios '
            'se guardaron. Consulta nuevamente tu perfil '
            'antes de volver a intentarlo.';
      }

      return null;
    } finally {
      if (_vigente(requestId, token)) {
        _isSaving = false;

        _notificar();
      }
    }
  }

  bool _esResultadoIncierto(Object error) {
    if (error is ApiException) {
      return error.statusCode >= 500 ||
          error.statusCode == 408 ||
          error.code == 'INVALID_RESPONSE' ||
          (error.statusCode >= 200 && error.statusCode < 300);
    }

    return true;
  }

  void _procesarError(Object error) {
    if (error is ApiException) {
      _error = error.message;
      _errorCode = error.code;
      _statusCode = error.statusCode;

      _errors = Map<String, dynamic>.from(error.errors ?? const {});

      return;
    }

    if (error is TimeoutException) {
      _error = 'El servidor tardó demasiado en responder.';

      return;
    }

    if (error is http.ClientException) {
      _error = 'No fue posible conectar con SIGAC.';

      return;
    }

    _error = 'No fue posible completar la operación.';
  }

  void _limpiarErrores() {
    _error = null;
    _errorCode = null;
    _statusCode = null;
    _errors = {};
  }

  void limpiarErrorCampo(String field) {
    if (_errors.remove(field) != null) {
      _notificar();
    }
  }

  void _prepararSesion(String token) {
    if (_sessionToken != token) {
      _reiniciar();

      _sessionToken = token;
    }
  }

  bool _vigente(int requestId, String token) {
    return !_disposed && _requestId == requestId && _sessionToken == token;
  }

  void _reiniciar() {
    _requestId++;

    _sessionToken = null;
    _profile = null;
    _documentTypes = const [];

    _isLoading = false;
    _isSaving = false;
    _resultadoIncierto = false;

    _limpiarErrores();
  }

  void limpiar() {
    if (_disposed) return;

    _reiniciar();

    _notificar();
  }

  void _notificar() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _reiniciar();

    super.dispose();
  }
}
