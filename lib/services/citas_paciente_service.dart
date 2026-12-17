import '../models/cita.dart';
import '../models/paginated_response.dart';
import '../models/disponibilidad.dart';

import 'api_service.dart';

class CitasPacienteService {
  final ApiService _api;

  CitasPacienteService(this._api);

  static const _endpoint = '/paciente/citas';

  Future<PaginatedResponse<Cita>> listar({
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
      (json) => PaginatedResponse<Cita>.fromJson(json, Cita.fromJson),
    );
  }

  Future<Cita> obtener({required String token, required int idcita}) async {
    final response = await _api.get('$_endpoint/$idcita', token: token);

    return _api.decodeModel(response, Cita.fromJson, key: 'cita');
  }

  Future<Disponibilidad> consultarDisponibilidad({
    required String token,
    required int idcita,
    required String desde,
    required String hasta,
    int? idSede,
  }) async {
    final query = Uri(
      queryParameters: {
        'desde': desde,
        'hasta': hasta,
        if (idSede != null) 'idsede': idSede.toString(),
      },
    ).query;

    final response = await _api.get(
      '$_endpoint/$idcita/disponibilidad?$query',
      token: token,
    );

    return _api.decodeModel(response, Disponibilidad.fromJson);
  }

  Future<Cita> editarDetalle({
    required String token,
    required int idcita,
    required String? detalle,
  }) async {
    final response = await _api.patch(
      '$_endpoint/$idcita',
      token: token,
      body: {'detalle': detalle},
    );

    return _api.decodeModel(response, Cita.fromJson, key: 'cita');
  }

  Future<Cita> reprogramar({
    required String token,
    required int idcita,
    required int idHorario,
  }) async {
    final response = await _api.patch(
      '$_endpoint/$idcita',
      token: token,
      body: {'idhorariodispo': idHorario},
    );

    return _api.decodeModel(response, Cita.fromJson, key: 'cita');
  }

  Future<Cita> cancelar({required String token, required int idcita}) async {
    final response = await _api.patch(
      '$_endpoint/$idcita/cancelar',
      token: token,
      body: const {},
    );

    return _api.decodeModel(response, Cita.fromJson, key: 'cita');
  }
}
