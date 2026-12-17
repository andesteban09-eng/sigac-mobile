import '../models/cita_profesional.dart';
import '../models/paginated_response.dart';
import 'api_service.dart';

class CitasProfesionalService {
  final ApiService _api;

  CitasProfesionalService(this._api);

  static const _endpoint = '/profesional/citas';

  Future<PaginatedResponse<CitaProfesional>> listar({
    required String token,
    String? estado,
    String? desde,
    String? hasta,
    int page = 1,
    int perPage = 15,
  }) async {
    final query = Uri(
      queryParameters: {
        'estado': ?estado,
        'desde': ?desde,
        'hasta': ?hasta,
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
    ).query;

    final response = await _api.get('$_endpoint?$query', token: token);

    return _api.decodeModel(
      response,
      (json) => PaginatedResponse<CitaProfesional>.fromJson(
        json,
        CitaProfesional.fromJson,
      ),
    );
  }

  Future<CitaProfesional> obtener({
    required String token,
    required int idcita,
  }) async {
    final response = await _api.get('$_endpoint/$idcita', token: token);

    return _api.decodeModel(response, CitaProfesional.fromJson, key: 'cita');
  }

  Future<CitaProfesional> realizar({
    required String token,
    required int idcita,
  }) async {
    final response = await _api.patch(
      '$_endpoint/$idcita/realizar',
      token: token,
      body: const {},
    );

    return _api.decodeModel(response, CitaProfesional.fromJson, key: 'cita');
  }
}
