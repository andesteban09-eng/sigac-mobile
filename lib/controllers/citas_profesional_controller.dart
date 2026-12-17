import '../models/cita_profesional.dart';
import '../models/paginated_response.dart';
import '../services/citas_profesional_service.dart';

import 'citas_list_controller.dart';

class CitasProfesionalController extends CitasListController<CitaProfesional> {
  final CitasProfesionalService _service;

  CitasProfesionalController(this._service);

  @override
  Future<PaginatedResponse<CitaProfesional>> listarCitas({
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
  Future<CitaProfesional> obtenerCita({
    required String token,
    required int idcita,
  }) {
    return _service.obtener(token: token, idcita: idcita);
  }

  Future<CitaProfesional?> realizar({
    required String token,
    required int idcita,
  }) {
    return modificar(
      idcita: idcita,
      operacion: () => _service.realizar(token: token, idcita: idcita),
    );
  }

  @override
  Future<CitaProfesional?> verificarResultado({
    required String token,
    required int idcita,
  }) async {
    if (isDisposed || isSubmitting) return null;

    final sesion = sessionId;

    final cita = await obtener(token: token, idcita: idcita);

    if (!sesionVigente(sesion) || cita == null) {
      return null;
    }

    // Si ya no está confirmada, conocemos su nuevo estado.
    // Si continúa confirmada, conservamos el bloqueo.

    if (cita.estado != 'Confirmada') {
      resolverIncertidumbre(idcita);
    }

    return cita;
  }
}
