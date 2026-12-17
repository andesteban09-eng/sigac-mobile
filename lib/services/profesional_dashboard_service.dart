import '../models/profesional_dashboard.dart';
import 'api_service.dart';

class ProfesionalDashboardService {
  final ApiService _api;

  ProfesionalDashboardService(this._api);

  Future<ProfesionalDashboard> consultar({required String token}) async {
    final response = await _api.get('/profesional/dashboard', token: token);

    return _api.decodeModel(response, ProfesionalDashboard.fromJson);
  }
}
