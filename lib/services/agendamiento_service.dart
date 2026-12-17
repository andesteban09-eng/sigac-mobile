import '../models/cita.dart';
import '../models/disponibilidad.dart';
import '../models/servicio.dart';
import '../models/tipo_servicio.dart';
import 'api_service.dart';

class AgendamientoService {
  final ApiService _api;

  AgendamientoService(this._api);

  Future<List<TipoServicio>> consultarTipos({required String token}) async {
    final response = await _api.get('/paciente/tipos-servicio', token: token);

    return _api.decodeList(
      response,
      TipoServicio.fromJson,
      key: 'tipos_servicio',
    );
  }

  Future<List<Servicio>> consultarServicios({
    required String token,
    required int idTipoServicio,
  }) async {
    final response = await _api.get(
      '/paciente/tipos-servicio/$idTipoServicio/servicios',
      token: token,
    );

    return _api.decodeList(response, Servicio.fromJson, key: 'servicios');
  }

  Future<Disponibilidad> consultarDisponibilidad({
    required String token,
    required int idServicio,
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
      '/paciente/servicios/$idServicio/disponibilidad?$query',
      token: token,
    );

    return _api.decodeModel(response, Disponibilidad.fromJson);
  }

  Future<Cita> agendar({
    required String token,
    required int idTipoServicio,
    required int idServicio,
    required int idHorario,
    String? detalle,
  }) async {
    final response = await _api.post(
      '/paciente/citas',
      token: token,
      body: {
        'idtiposervicio': idTipoServicio,
        'idservicio': idServicio,
        'idhorariodispo': idHorario,
        'detalle': detalle,
      },
    );

    return _api.decodeModel(
      response,
      Cita.fromJson,
      expectedStatus: 201,
      key: 'cita',
    );
  }
}
