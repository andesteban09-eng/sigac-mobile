import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/paginated_response.dart';

abstract class CitasListController<T> extends ChangeNotifier {
  PaginatedResponse<T>? _resultado;

  bool _isLoading = false;
  bool _disposed = false;

  String? _error;
  int? _statusCode;

  String? _estado;
  String? _desde;
  String? _hasta;

  int _requestId = 0;
  int _sessionId = 0;
  int _paginaConsultada = 1;

  int? _citaEnProceso;

  final Set<int> _resultadosInciertos = {};

  PaginatedResponse<T>? get resultado => _resultado;

  List<T> get citas => _resultado?.data ?? const [];

  bool get isLoading => _isLoading;

  bool get isSubmitting => _citaEnProceso != null;

  int? get citaEnProceso => _citaEnProceso;

  String? get error => _error;

  int? get statusCode => _statusCode;

  String? get estado => _estado;

  String? get desde => _desde;

  String? get hasta => _hasta;

  int get currentPage => _resultado?.currentPage ?? _paginaConsultada;

  int get lastPage => _resultado?.lastPage ?? 1;

  int get total => _resultado?.total ?? 0;

  bool get hasNextPage => _resultado?.hasNextPage ?? false;

  bool get hasPreviousPage => _resultado?.hasPreviousPage ?? false;

  @protected
  bool get isDisposed => _disposed;

  @protected
  int get sessionId => _sessionId;

  bool requiereVerificacion(int idcita) =>
      _resultadosInciertos.contains(idcita);

  // Operaciones que debe proporcionar cada controlador.

  @protected
  Future<PaginatedResponse<T>> listarCitas({
    required String token,
    String? estado,
    String? desde,
    String? hasta,
    required int page,
  });

  @protected
  Future<T> obtenerCita({required String token, required int idcita});

  Future<T?> verificarResultado({required String token, required int idcita});

  // Consultas paginadas.

  Future<void> cargar({required String token, int page = 1}) async {
    if (_disposed) return;

    _paginaConsultada = page;

    final requestId = ++_requestId;

    _isLoading = true;
    _error = null;
    _statusCode = null;
    _resultado = null;

    notifyListeners();

    try {
      final resultado = await listarCitas(
        token: token,
        estado: _estado,
        desde: _desde,
        hasta: _hasta,
        page: page,
      );

      if (!_peticionVigente(requestId)) return;

      _resultado = resultado;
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

      _error = 'Ocurrió un error al consultar las citas.';
    } finally {
      if (_peticionVigente(requestId)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Filtros.

  Future<void> aplicarFiltros({
    required String token,
    String? estado,
    String? desde,
    String? hasta,
  }) async {
    if (_disposed || isSubmitting) return;

    _estado = estado;
    _desde = desde;
    _hasta = hasta;

    await cargar(token: token);
  }

  Future<void> limpiarFiltros({required String token}) {
    return aplicarFiltros(token: token);
  }

  // Paginación.

  Future<void> siguientePagina({required String token}) async {
    if (_disposed || _isLoading || isSubmitting || !hasNextPage) {
      return;
    }

    await cargar(token: token, page: currentPage + 1);
  }

  Future<void> anteriorPagina({required String token}) async {
    if (_disposed || _isLoading || isSubmitting || !hasPreviousPage) {
      return;
    }

    await cargar(token: token, page: currentPage - 1);
  }

  Future<void> actualizar({required String token}) async {
    if (_disposed) return;

    final sessionId = _sessionId;

    await cargar(token: token, page: _paginaConsultada);

    if (!sesionVigente(sessionId)) return;

    final resultado = _resultado;

    if (resultado != null && resultado.currentPage > resultado.lastPage) {
      await cargar(token: token, page: resultado.lastPage);
    }
  }

  // Consulta individual.

  Future<T?> obtener({required String token, required int idcita}) {
    return consultar(() => obtenerCita(token: token, idcita: idcita));
  }

  @protected
  Future<R?> consultar<R>(Future<R> Function() operacion) async {
    if (_disposed) return null;

    final sessionId = _sessionId;

    try {
      final resultado = await operacion();

      if (!sesionVigente(sessionId)) return null;

      return resultado;
    } catch (_) {
      if (!sesionVigente(sessionId)) return null;

      rethrow;
    }
  }

  // Ejecución segura de modificaciones.

  @protected
  Future<T?> modificar({
    required int idcita,
    required Future<T> Function() operacion,
  }) async {
    if (_disposed || isSubmitting) return null;

    if (requiereVerificacion(idcita)) {
      throw const ApiException(
        statusCode: 409,
        message: 'Debes verificar el estado actual de la cita.',
        code: 'VERIFICATION_REQUIRED',
      );
    }

    final sessionId = _sessionId;

    _citaEnProceso = idcita;

    notifyListeners();

    try {
      final cita = await operacion();

      if (!sesionVigente(sessionId)) return null;

      _resultadosInciertos.remove(idcita);

      return cita;
    } on ApiException catch (exception) {
      if (!sesionVigente(sessionId)) return null;

      final statusCode = exception.statusCode;

      if (statusCode >= 500 ||
          statusCode == 408 ||
          (statusCode >= 200 && statusCode < 300)) {
        _resultadosInciertos.add(idcita);
      }

      rethrow;
    } catch (_) {
      if (!sesionVigente(sessionId)) return null;

      _resultadosInciertos.add(idcita);

      rethrow;
    } finally {
      if (sesionVigente(sessionId)) {
        _citaEnProceso = null;
        notifyListeners();
      }
    }
  }

  @protected
  void resolverIncertidumbre(int idcita) {
    if (_disposed) return;

    if (_resultadosInciertos.remove(idcita)) {
      notifyListeners();
    }
  }

  // Protección de peticiones y sesiones.

  bool _peticionVigente(int requestId) => !_disposed && requestId == _requestId;

  @protected
  bool sesionVigente(int sessionId) => !_disposed && sessionId == _sessionId;

  // Ciclo de vida.

  void limpiar() {
    if (_disposed) return;

    _requestId++;
    _sessionId++;

    _resultado = null;
    _isLoading = false;
    _error = null;
    _statusCode = null;

    _estado = null;
    _desde = null;
    _hasta = null;

    _paginaConsultada = 1;
    _citaEnProceso = null;

    _resultadosInciertos.clear();

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    _requestId++;
    _sessionId++;

    super.dispose();
  }
}
