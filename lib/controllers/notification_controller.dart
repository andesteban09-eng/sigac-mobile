import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../models/api_exception.dart';
import '../models/notificacion.dart';
import '../models/paginated_response.dart';

import '../services/notification_service.dart';
import '../services/notificaciones_api_service.dart';

class NotificationController extends ChangeNotifier {
  final NotificationService _firebase;
  final NotificacionesApiService _api;

  final Future<void> Function(String token) onUnauthorized;

  NotificationController({
    required this._firebase,
    required this._api,
    required this.onUnauthorized,
  });
  String? _sessionToken;
  String? _registeredFcmToken;

  int _sessionId = 0;
  int _countRequestId = 0;

  int? _noLeidas;

  bool _disposed = false;
  bool _initialized = false;
  bool _permissionRequested = false;

  bool _pushRegistered = false;

  String? _pushError;
  String? _countError;
  PaginatedResponse<Notificacion>? _historial;

  int _historyRequestId = 0;
  int _paginaConsultada = 1;

  bool _soloNoLeidas = false;
  bool _historyLoading = false;
  bool _markingAsRead = false;
  bool _historialAbierto = false;

  int get sessionVersion => _sessionId;

  bool esSesionActual(int version) {
    return !_disposed && _sessionToken != null && version == _sessionId;
  }

  String? _historyError;
  String? _readError;

  List<Notificacion> get notificaciones => _historial?.data ?? const [];

  bool get soloNoLeidas => _soloNoLeidas;
  bool get historyLoading => _historyLoading;
  bool get markingAsRead => _markingAsRead;

  String? get historyError => _historyError;
  String? get readError => _readError;

  int get currentPage => _historial?.currentPage ?? _paginaConsultada;

  int get lastPage => _historial?.lastPage ?? 1;
  int get total => _historial?.total ?? 0;

  bool get hasNextPage => _historial?.hasNextPage ?? false;

  bool get hasPreviousPage => _historial?.hasPreviousPage ?? false;

  Future<void> _deviceQueue = Future<void>.value();

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  int? get noLeidas => _noLeidas;

  bool get pushRegistered => _pushRegistered;

  String? get pushError => _pushError;

  String? get countError => _countError;

  bool _sesionVigente(int sessionId, String token) {
    return !_disposed && _sessionId == sessionId && _sessionToken == token;
  }

  void initialize() {
    if (_initialized || _disposed) return;

    _initialized = true;

    _tokenSubscription = _firebase.onTokenRefresh.listen(
      (_) {
        unawaited(sincronizarDispositivo(forzar: true));
      },
      onError: (Object error) {
        if (_disposed || _sessionToken == null) return;

        _pushError = 'No fue posible renovar las notificaciones push.';
        notifyListeners();
      },
    );

    _messageSubscription = _firebase.onMessage.listen((_) {
      if (_sessionToken == null || _disposed) return;

      unawaited(sincronizarNotificaciones());
    });
  }

  void cambiarSesion(String? token) {
    if (_disposed || token == _sessionToken) return;

    _sessionId++;
    _countRequestId++;

    _sessionToken = token;
    _registeredFcmToken = null;

    _noLeidas = null;
    _pushRegistered = false;

    _pushError = null;
    _countError = null;

    _historyRequestId++;

    _historial = null;
    _paginaConsultada = 1;

    _soloNoLeidas = false;
    _historyLoading = false;
    _markingAsRead = false;
    _historialAbierto = false;

    _historyError = null;
    _readError = null;

    notifyListeners();

    if (token == null) return;

    unawaited(actualizarContador());

    unawaited(sincronizarDispositivo(solicitarPermiso: true));
  }

  Future<void> sincronizarDispositivo({
    bool solicitarPermiso = false,
    bool forzar = false,
  }) {
    final token = _sessionToken;

    if (_disposed || token == null) {
      return Future<void>.value();
    }

    final sessionId = _sessionId;

    _deviceQueue = _deviceQueue.then((_) async {
      if (!_sesionVigente(sessionId, token)) return;

      await _sincronizar(
        token: token,
        sessionId: sessionId,
        solicitarPermiso: solicitarPermiso,
        forzar: forzar,
      );
    });

    return _deviceQueue;
  }

  Future<void> _sincronizar({
    required String token,
    required int sessionId,
    required bool solicitarPermiso,
    required bool forzar,
  }) async {
    try {
      var settings = await _firebase.getSettings();

      if (!_sesionVigente(sessionId, token)) return;

      if (solicitarPermiso &&
          !_permissionRequested &&
          settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        _permissionRequested = true;

        settings = await _firebase.requestPermission();
      }

      if (!_sesionVigente(sessionId, token)) return;

      final permitido =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      if (!permitido) {
        await _api.desvincularDispositivo(token: token);

        if (!_sesionVigente(sessionId, token)) return;

        _registeredFcmToken = null;
        _pushRegistered = false;
        _pushError = null;

        notifyListeners();

        return;
      }

      final fcmToken = await _firebase.getToken();

      if (!_sesionVigente(sessionId, token)) return;

      if (fcmToken == null || fcmToken.isEmpty) {
        _pushRegistered = false;
        _pushError = 'No fue posible obtener el token de notificaciones.';

        notifyListeners();

        return;
      }

      if (!forzar && _pushRegistered && _registeredFcmToken == fcmToken) {
        return;
      }

      final plataforma = switch (defaultTargetPlatform) {
        TargetPlatform.android => 'android',
        TargetPlatform.iOS => 'ios',
        _ => null,
      };

      if (kIsWeb || plataforma == null) return;

      await _api.registrarDispositivo(
        token: token,
        fcmToken: fcmToken,
        plataforma: plataforma,
      );

      if (!_sesionVigente(sessionId, token)) return;

      _registeredFcmToken = fcmToken;
      _pushRegistered = true;
      _pushError = null;

      notifyListeners();
    } on ApiException catch (exception) {
      if (!_sesionVigente(sessionId, token)) return;

      _pushRegistered = false;
      _pushError = exception.message;

      notifyListeners();

      if (exception.statusCode == 401) {
        await onUnauthorized(token);
      }
    } catch (_) {
      if (!_sesionVigente(sessionId, token)) return;

      _pushRegistered = false;
      _pushError = 'No fue posible sincronizar las notificaciones push.';

      notifyListeners();
    }
  }

  Future<void> actualizarContador() async {
    final token = _sessionToken;

    if (_disposed || token == null) return;

    final sessionId = _sessionId;
    final requestId = ++_countRequestId;

    bool vigente() {
      return _sesionVigente(sessionId, token) && requestId == _countRequestId;
    }

    try {
      final cantidad = await _api.contarNoLeidas(token: token);

      if (!vigente()) return;

      _noLeidas = cantidad;
      _countError = null;

      notifyListeners();
    } on ApiException catch (exception) {
      if (!vigente()) return;

      _countError = exception.message;

      notifyListeners();

      if (exception.statusCode == 401) {
        await onUnauthorized(token);
      }
    } catch (_) {
      if (!vigente()) return;

      _countError = 'No fue posible actualizar las notificaciones.';

      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _sessionId++;
    _countRequestId++;

    _sessionToken = null;
    _registeredFcmToken = null;

    _historyRequestId++;
    _historial = null;

    unawaited(_tokenSubscription?.cancel());
    unawaited(_messageSubscription?.cancel());

    super.dispose();
  }

  Future<void> cargarHistorial({
    int page = 1,
    bool conservarHistorial = false,
  }) async {
    final token = _sessionToken;

    if (_disposed || token == null || _markingAsRead) {
      return;
    }

    final sessionId = _sessionId;
    final requestId = ++_historyRequestId;

    _paginaConsultada = page;
    _historyLoading = true;
    _historyError = null;

    if (!conservarHistorial) {
      _historial = null;
    }

    notifyListeners();

    bool vigente() {
      return _sesionVigente(sessionId, token) && requestId == _historyRequestId;
    }

    try {
      var resultado = await _api.listar(
        token: token,
        leida: _soloNoLeidas ? false : null,
        page: page,
      );

      if (!vigente()) return;

      if (resultado.currentPage > resultado.lastPage) {
        resultado = await _api.listar(
          token: token,
          leida: _soloNoLeidas ? false : null,
          page: resultado.lastPage,
        );
      }

      if (!vigente()) return;

      _historial = resultado;
      _paginaConsultada = resultado.currentPage;
    } on ApiException catch (exception) {
      if (!vigente()) return;

      _historyError = exception.message;

      if (exception.statusCode == 401) {
        await onUnauthorized(token);
      }
    } on TimeoutException {
      if (!vigente()) return;

      _historyError = 'El servidor tardó demasiado en responder.';
    } catch (_) {
      if (!vigente()) return;

      _historyError = 'No fue posible consultar las notificaciones.';
    } finally {
      if (vigente()) {
        _historyLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> aplicarFiltro({required bool soloNoLeidas}) async {
    if (_disposed || _markingAsRead || _soloNoLeidas == soloNoLeidas) {
      return;
    }

    _soloNoLeidas = soloNoLeidas;
    _readError = null;

    await cargarHistorial();
  }

  Future<void> siguientePagina() async {
    if (_historyLoading || _markingAsRead || !hasNextPage) {
      return;
    }

    await cargarHistorial(page: currentPage + 1);
  }

  Future<void> anteriorPagina() async {
    if (_historyLoading || _markingAsRead || !hasPreviousPage) {
      return;
    }

    await cargarHistorial(page: currentPage - 1);
  }

  Future<void> actualizarHistorial() async {
    if (_disposed || _markingAsRead) return;

    await Future.wait<void>([
      cargarHistorial(page: _paginaConsultada, conservarHistorial: true),
      actualizarContador(),
    ]);
  }

  void abrirHistorial() {
    if (_disposed) return;

    _historialAbierto = true;
    _soloNoLeidas = false;
    _paginaConsultada = 1;
    _readError = null;

    unawaited(actualizarHistorial());
  }

  void cerrarHistorial() {
    _historialAbierto = false;
  }

  Future<void> sincronizarNotificaciones() async {
    if (_disposed || _markingAsRead) return;

    if (_historialAbierto) {
      await actualizarHistorial();
    } else {
      await actualizarContador();
    }
  }

  Future<void> marcarComoLeida(String id) {
    return _procesarLectura(
      (token) => _api.marcarComoLeida(token: token, id: id),
    );
  }

  Future<void> marcarTodasComoLeidas() {
    return _procesarLectura(
      (token) => _api.marcarTodasComoLeidas(token: token),
    );
  }

  Future<void> _procesarLectura(
    Future<void> Function(String token) operacion,
  ) async {
    final token = _sessionToken;

    if (_disposed || token == null || _markingAsRead || _historyLoading) {
      return;
    }

    final sessionId = _sessionId;

    _markingAsRead = true;
    _readError = null;

    // Invalidar consultas del contador anteriores a la escritura.
    _countRequestId++;

    notifyListeners();

    try {
      await operacion(token);
    } on ApiException catch (exception) {
      if (!_sesionVigente(sessionId, token)) return;

      _readError = exception.message;

      if (exception.statusCode == 401) {
        await onUnauthorized(token);
      }
    } on TimeoutException {
      if (!_sesionVigente(sessionId, token)) return;

      _readError =
          'No fue posible confirmar la operación. '
          'Consulta nuevamente las notificaciones.';
    } catch (_) {
      if (!_sesionVigente(sessionId, token)) return;

      _readError = 'No fue posible actualizar la lectura.';
    } finally {
      if (_sesionVigente(sessionId, token)) {
        _markingAsRead = false;

        notifyListeners();

        await sincronizarNotificaciones();
      }
    }
  }
}
