import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_exception.dart';
import '../models/tipo_servicio.dart';
import '../models/servicio.dart';
import '../models/disponibilidad.dart';
import '../models/horario_disponible.dart';
import '../utils/date_formatter.dart';
import '../models/cita.dart';
import '../services/agendamiento_service.dart';

class AgendamientoController extends ChangeNotifier {
  final AgendamientoService _service;

  AgendamientoController(this._service);

  List<TipoServicio> _tipos = [];
  List<Servicio> _servicios = [];

  TipoServicio? _tipoSeleccionado;
  Servicio? _servicioSeleccionado;

  Disponibilidad? _disponibilidad;
  String? _fechaSeleccionada;
  HorarioDisponible? _horarioSeleccionado;

  String _detalle = '';

  int _paso = 0;

  bool _isLoading = false;
  bool _disposed = false;

  String? _error;
  int? _statusCode;

  String? _errorCode;
  String? _mensajeRegistro;

  Cita? _citaRegistrada;

  bool _isSubmitting = false;
  bool _resultadoIncierto = false;

  int _requestId = 0;

  DateTime _mesVisible = _mesActual();

  static DateTime _mesActual() {
    final hoy = DateFormatter.hoyColombia();

    return DateTime(hoy.year, hoy.month);
  }

  // Getters.

  List<TipoServicio> get tipos => List.unmodifiable(_tipos);

  List<Servicio> get servicios => List.unmodifiable(_servicios);

  TipoServicio? get tipoSeleccionado => _tipoSeleccionado;

  Servicio? get servicioSeleccionado => _servicioSeleccionado;

  Disponibilidad? get disponibilidad => _disponibilidad;

  String? get fechaSeleccionada => _fechaSeleccionada;

  HorarioDisponible? get horarioSeleccionado => _horarioSeleccionado;

  String get detalle => _detalle;

  int get paso => _paso;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int? get statusCode => _statusCode;

  List<HorarioDisponible> get horariosDelDia {
    final fecha = _fechaSeleccionada;

    if (fecha == null) {
      return [];
    }

    return _disponibilidad?.horariosPorFecha(fecha) ?? [];
  }

  bool get puedeContinuar {
    if (_isLoading ||
        _isSubmitting ||
        _error != null ||
        _resultadoIncierto ||
        _citaRegistrada != null) {
      return false;
    }

    return switch (_paso) {
      0 => _tipoSeleccionado != null,
      1 => _servicioSeleccionado != null,
      2 => _horarioSeleccionado != null,
      3 => puedeConfirmar,
      _ => false,
    };
  }

  DateTime get mesVisible => _mesVisible;

  bool get puedeRetrocederMes {
    return !_isLoading && _mesVisible.isAfter(_mesActual());
  }

  bool get puedeAvanzarMes {
    return !_isLoading && !_disposed;
  }

  Set<String> get fechasDisponibles {
    return Set<String>.unmodifiable(
      _disponibilidad?.fechasDisponibles ?? const <String>[],
    );
  }

  String? get errorCode => _errorCode;

  String? get mensajeRegistro => _mensajeRegistro;

  Cita? get citaRegistrada => _citaRegistrada;

  bool get isSubmitting => _isSubmitting;

  bool get resultadoIncierto => _resultadoIncierto;

  bool get agendamientoExitoso => _citaRegistrada != null;

  bool get puedeConfirmar {
    return !_disposed &&
        !_isLoading &&
        !_isSubmitting &&
        !_resultadoIncierto &&
        _citaRegistrada == null &&
        _paso == 3 &&
        _tipoSeleccionado != null &&
        _servicioSeleccionado != null &&
        _horarioSeleccionado != null &&
        _detalle.runes.length <= 100;
  }

  // Catálogo.

  Future<void> cargarTipos({required String token}) async {
    await _ejecutar(() => _service.consultarTipos(token: token), (resultado) {
      _tipos = resultado;

      if (_tipoSeleccionado != null &&
          !_tipos.any((tipo) => tipo.id == _tipoSeleccionado!.id)) {
        _tipoSeleccionado = null;
        _servicios = [];
        _servicioSeleccionado = null;
        _limpiarDisponibilidad();
      }
    });
  }

  void seleccionarTipo(TipoServicio tipo) {
    if (_isLoading || _disposed) return;

    if (!_tipos.any((item) => item.id == tipo.id)) {
      return;
    }

    if (_tipoSeleccionado?.id == tipo.id) {
      return;
    }

    _tipoSeleccionado = tipo;

    _servicios = [];
    _servicioSeleccionado = null;

    _limpiarDisponibilidad();

    _error = null;
    _statusCode = null;

    notifyListeners();
  }

  Future<void> cargarServicios({required String token}) async {
    final tipo = _tipoSeleccionado;

    if (tipo == null) return;

    await _ejecutar(
      () => _service.consultarServicios(token: token, idTipoServicio: tipo.id),
      (resultado) {
        _servicios = resultado;

        if (_servicioSeleccionado != null &&
            !_servicios.any(
              (servicio) => servicio.id == _servicioSeleccionado!.id,
            )) {
          _servicioSeleccionado = null;
          _limpiarDisponibilidad();
        }
      },
    );
  }

  void seleccionarServicio(Servicio servicio) {
    if (_isLoading || _disposed) return;

    if (!_servicios.any((item) => item.id == servicio.id)) {
      return;
    }

    if (servicio.idTipoServicio != _tipoSeleccionado?.id) {
      return;
    }

    if (_servicioSeleccionado?.id == servicio.id) {
      return;
    }

    _servicioSeleccionado = servicio;

    _mesVisible = _mesActual();

    _limpiarDisponibilidad();

    _error = null;
    _statusCode = null;

    notifyListeners();
  }

  // Disponibilidad.

  Future<void> cargarDisponibilidad({
    required String token,
    required String desde,
    required String hasta,
    int? idSede,
  }) async {
    final servicio = _servicioSeleccionado;

    if (servicio == null || _isLoading || _disposed) {
      return;
    }

    _limpiarDisponibilidad();

    await _ejecutar(
      () => _service.consultarDisponibilidad(
        token: token,
        idServicio: servicio.id,
        desde: desde,
        hasta: hasta,
        idSede: idSede,
      ),
      (resultado) {
        _disponibilidad = resultado;
      },
    );
  }

  void seleccionarFecha(String fecha) {
    if (_isLoading || _disposed) return;

    if (_disponibilidad?.tieneDisponibilidad(fecha) != true) {
      return;
    }

    if (_fechaSeleccionada == fecha) return;

    _fechaSeleccionada = fecha;
    _horarioSeleccionado = null;

    notifyListeners();
  }

  void seleccionarHorario(HorarioDisponible horario) {
    if (_isLoading || _disposed) return;

    if (!horariosDelDia.any((item) => item.id == horario.id)) {
      return;
    }

    _horarioSeleccionado = horario;

    notifyListeners();
  }

  void actualizarDetalle(String detalle) {
    if (_disposed ||
        _isLoading ||
        _resultadoIncierto ||
        _citaRegistrada != null) {
      return;
    }

    _detalle = detalle;

    _mensajeRegistro = null;
    _errorCode = null;
    _statusCode = null;

    notifyListeners();
  }

  Future<void> confirmar({required String token}) async {
    if (!puedeConfirmar) return;

    final tipo = _tipoSeleccionado!;
    final servicio = _servicioSeleccionado!;
    final horario = _horarioSeleccionado!;
    final detalle = _detalle.trim();

    final requestId = ++_requestId;

    _isSubmitting = true;
    _isLoading = true;

    _error = null;
    _statusCode = null;
    _errorCode = null;
    _mensajeRegistro = null;
    _resultadoIncierto = false;

    notifyListeners();

    try {
      final cita = await _service.agendar(
        token: token,
        idTipoServicio: tipo.id,
        idServicio: servicio.id,
        idHorario: horario.id,
        detalle: detalle.isEmpty ? null : detalle,
      );

      if (!_peticionVigente(requestId)) return;

      _citaRegistrada = cita;
      _statusCode = 201;
    } on ApiException catch (e) {
      if (!_peticionVigente(requestId)) return;

      _statusCode = e.statusCode;
      _errorCode = e.code;

      if (e.statusCode == 409 && e.code == 'SCHEDULE_UNAVAILABLE') {
        _limpiarDisponibilidad();

        _paso = 2;

        _mensajeRegistro =
            'El horario seleccionado ya no está disponible. '
            'Selecciona otro horario.';
      } else if (e.statusCode >= 500 ||
          e.code == 'INVALID_RESPONSE' ||
          (e.statusCode >= 200 && e.statusCode < 300)) {
        _marcarResultadoIncierto();
      } else {
        _mensajeRegistro = e.message;
      }
    } on TimeoutException {
      if (!_peticionVigente(requestId)) return;

      _marcarResultadoIncierto();
    } on http.ClientException {
      if (!_peticionVigente(requestId)) return;

      _marcarResultadoIncierto();
    } catch (_) {
      if (!_peticionVigente(requestId)) return;

      _marcarResultadoIncierto();
    } finally {
      if (_peticionVigente(requestId)) {
        _isSubmitting = false;
        _isLoading = false;

        notifyListeners();
      }
    }
  }

  void _marcarResultadoIncierto() {
    _resultadoIncierto = true;

    _mensajeRegistro =
        'No pudimos confirmar el resultado del agendamiento. '
        'Es posible que tu cita haya sido registrada. '
        'Consulta tus citas en SIGAC antes de intentar nuevamente.';
  }

  // Navegación entre pasos.

  void siguiente() {
    if (_disposed || !puedeContinuar) return;

    if (_paso < 3) {
      _paso++;

      notifyListeners();
    }
  }

  void anterior() {
    if (_disposed ||
        _isLoading ||
        _resultadoIncierto ||
        _citaRegistrada != null) {
      return;
    }

    if (_paso > 0) {
      _paso--;

      _error = null;
      _statusCode = null;
      _errorCode = null;
      _mensajeRegistro = null;

      notifyListeners();
    }
  }

  // Manejo centralizado de peticiones.

  Future<void> _ejecutar<T>(
    Future<T> Function() operacion,
    void Function(T resultado) aplicar,
  ) async {
    if (_disposed || _isLoading) return;

    final requestId = ++_requestId;

    _isLoading = true;
    _error = null;
    _statusCode = null;

    notifyListeners();

    try {
      final resultado = await operacion();

      if (!_peticionVigente(requestId)) return;

      aplicar(resultado);
    } on ApiException catch (e) {
      if (!_peticionVigente(requestId)) return;

      _statusCode = e.statusCode;
      _error = e.message;
    } on TimeoutException {
      if (!_peticionVigente(requestId)) return;

      _error = 'El servidor tardó demasiado en responder.';
    } on http.ClientException {
      if (!_peticionVigente(requestId)) return;

      _error = 'No fue posible conectar con SIGAC.';
    } catch (_) {
      if (!_peticionVigente(requestId)) return;

      _error = 'No fue posible consultar la información.';
    } finally {
      if (_peticionVigente(requestId)) {
        _isLoading = false;

        notifyListeners();
      }
    }
  }

  bool _peticionVigente(int requestId) {
    return !_disposed && requestId == _requestId;
  }

  void _limpiarDisponibilidad() {
    _disponibilidad = null;
    _fechaSeleccionada = null;
    _horarioSeleccionado = null;
  }

  void limpiar() {
    if (_disposed) return;

    _requestId++;

    _tipos = [];
    _servicios = [];

    _tipoSeleccionado = null;
    _servicioSeleccionado = null;

    _limpiarDisponibilidad();

    _detalle = '';
    _paso = 0;
    _mesVisible = _mesActual();

    _isLoading = false;
    _isSubmitting = false;

    _error = null;
    _statusCode = null;
    _errorCode = null;
    _mensajeRegistro = null;

    _citaRegistrada = null;
    _resultadoIncierto = false;

    notifyListeners();
  }

  void limpiarMensajeRegistro() {
    if (_disposed || _isLoading || _resultadoIncierto) {
      return;
    }

    _mensajeRegistro = null;
    _errorCode = null;
    _statusCode = null;

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;

    super.dispose();
  }

  Future<void> cargarMes({required String token}) async {
    if (_disposed || _isLoading || _servicioSeleccionado == null) {
      return;
    }

    final hoy = DateFormatter.hoyColombia();

    final primerDia = DateTime(_mesVisible.year, _mesVisible.month);

    final ultimoDia = DateTime(_mesVisible.year, _mesVisible.month + 1, 0);

    final desde = primerDia.isBefore(hoy) ? hoy : primerDia;

    if (desde.isAfter(ultimoDia)) {
      return;
    }

    await cargarDisponibilidad(
      token: token,
      desde: DateFormatter.fechaIso(desde),
      hasta: DateFormatter.fechaIso(ultimoDia),
    );
  }

  Future<void> cambiarMes({
    required String token,
    required int desplazamiento,
  }) async {
    if (_disposed || _isLoading) return;

    if (desplazamiento != -1 && desplazamiento != 1) {
      return;
    }

    final nuevoMes = DateTime(
      _mesVisible.year,
      _mesVisible.month + desplazamiento,
    );

    if (nuevoMes.isBefore(_mesActual())) {
      return;
    }

    _mesVisible = nuevoMes;

    await cargarMes(token: token);
  }
}
