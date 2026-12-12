import 'dart:convert';

import '../models/api_exception.dart';
import '../models/paciente_dashboard.dart';
import 'api_service.dart';

class PacienteDashboardService {
  final ApiService _api;

  PacienteDashboardService(this._api);

  Future<PacienteDashboard> consultar({required String token}) async {
    final response = await _api.get('/paciente/dashboard', token: token);

    if (response.statusCode != 200) {
      String message = 'No fue posible consultar el panel del paciente.';

      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data is Map<String, dynamic> && data['message'] is String) {
          message = data['message'] as String;
        }
      } on FormatException {
        // Se conserva el mensaje predeterminado.
      }

      throw ApiException(statusCode: response.statusCode, message: message);
    }

    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    return PacienteDashboard.fromJson(data);
  }
}
