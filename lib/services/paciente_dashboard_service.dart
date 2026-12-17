import '../models/paciente_dashboard.dart';
import 'api_service.dart';

class PacienteDashboardService {
  final ApiService _api;

  PacienteDashboardService(this._api);

  Future<PacienteDashboard> consultar({required String token}) async {
    final response = await _api.get('/paciente/dashboard', token: token);

    return _api.decodeModel(response, PacienteDashboard.fromJson);
  }
}
