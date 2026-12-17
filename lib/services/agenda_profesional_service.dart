import '../models/agenda_profesional.dart';
import 'api_service.dart';

class AgendaProfesionalService {
  final ApiService _api;

  AgendaProfesionalService(this._api);

  Future<AgendaProfesional> consultar({
    required String token,
    required String desde,
    required String hasta,
  }) async {
    final query = Uri(queryParameters: {'desde': desde, 'hasta': hasta}).query;

    final response = await _api.get('/profesional/agenda?$query', token: token);

    return _api.decodeModel(response, AgendaProfesional.fromJson);
  }
}
