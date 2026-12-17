import '../models/notificacion.dart';
import '../models/paginated_response.dart';

import 'api_service.dart';

class NotificacionesApiService {
  final ApiService _apiService;

  NotificacionesApiService(this._apiService);

  Future<void> registrarDispositivo({
    required String token,
    required String fcmToken,
    required String plataforma,
  }) async {
    final response = await _apiService.put(
      '/dispositivos/actual',
      token: token,
      body: {'fcm_token': fcmToken, 'plataforma': plataforma},
    );

    _apiService.expectStatus(response, expectedStatus: 204);
  }

  Future<void> desvincularDispositivo({required String token}) async {
    final response = await _apiService.delete(
      '/dispositivos/actual',
      token: token,
    );

    _apiService.expectStatus(response, expectedStatus: 204);
  }

  Future<int> contarNoLeidas({required String token}) async {
    final response = await _apiService.get(
      '/notificaciones/no-leidas',
      token: token,
    );

    return _apiService.decodeModel<int>(response, (json) {
      final cantidad = json['no_leidas'] as int;

      if (cantidad < 0) {
        throw const FormatException('Contador de notificaciones inválido.');
      }

      return cantidad;
    });
  }

  Future<void> marcarComoLeida({
    required String token,
    required String id,
  }) async {
    final response = await _apiService.patch(
      '/notificaciones/${Uri.encodeComponent(id)}/leer',
      token: token,
      body: {},
    );

    _apiService.expectStatus(response, expectedStatus: 204);
  }

  Future<void> marcarTodasComoLeidas({required String token}) async {
    final response = await _apiService.patch(
      '/notificaciones/leer-todas',
      token: token,
      body: {},
    );

    _apiService.expectStatus(response, expectedStatus: 204);
  }

  Future<PaginatedResponse<Notificacion>> listar({
    required String token,
    bool? leida,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = Uri(
      queryParameters: {
        if (leida != null) 'leida': leida ? '1' : '0',
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
    ).query;

    final response = await _apiService.get(
      '/notificaciones?$query',
      token: token,
    );

    return _apiService.decodeModel(
      response,
      (json) =>
          PaginatedResponse<Notificacion>.fromJson(json, Notificacion.fromJson),
    );
  }
}
