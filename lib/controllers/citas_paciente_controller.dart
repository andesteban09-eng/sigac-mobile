import '../models/cita.dart';
import '../models/disponibilidad.dart';
import '../models/paginated_response.dart';
import '../services/citas_paciente_service.dart';

import 'citas_list_controller.dart';

class CitasPacienteController extends CitasListController<Cita> {
  final CitasPacienteService _service;

  CitasPacienteController(this._service);

  @override
  Future<PaginatedResponse<Cita>> listarCitas({
    required String token,
    String? estado,
    String? desde,
    String? hasta,
    required int page,
  }) {
    return _service.listar(
      token: token,
      estado: estado,
      desde: desde,
      hasta: hasta,
      page: page,
    );
  }

  @override
  Future<Cita> obtenerCita({required String token, required int idcita}) {
    return _service.obtener(token: token, idcita: idcita);
  }

  Future<Disponibilidad?> consultarDisponibilidad({
    required String token,
    required int idcita,
    required String desde,
    required String hasta,
    int? idSede,
  }) {
    return consultar(
      () => _service.consultarDisponibilidad(
        token: token,
        idcita: idcita,
        desde: desde,
        hasta: hasta,
        idSede: idSede,
      ),
    );
  }

  Future<Cita?> editarDetalle({
    required String token,
    required int idcita,
    required String? detalle,
  }) {
    return modificar(
      idcita: idcita,
      operacion: () => _service.editarDetalle(
        token: token,
        idcita: idcita,
        detalle: detalle,
      ),
    );
  }

  Future<Cita?> reprogramar({
    required String token,
    required int idcita,
    required int idHorario,
  }) {
    return modificar(
      idcita: idcita,
      operacion: () => _service.reprogramar(
        token: token,
        idcita: idcita,
        idHorario: idHorario,
      ),
    );
  }

  Future<Cita?> cancelar({required String token, required int idcita}) {
    return modificar(
      idcita: idcita,
      operacion: () => _service.cancelar(token: token, idcita: idcita),
    );
  }

  @override
  Future<Cita?> verificarResultado({
    required String token,
    required int idcita,
  }) async {
    if (isDisposed || isSubmitting) return null;

    // Consultar el estado actual no garantiza que una
    // modificación anterior haya terminado de ejecutarse.

    return obtener(token: token, idcita: idcita);
  }
}
