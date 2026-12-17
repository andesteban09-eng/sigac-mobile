import '../models/profile.dart';
import '../models/document_type.dart';

import 'api_service.dart';

class ProfileService {
  final ApiService _apiService;

  ProfileService(this._apiService);

  Future<Profile> consultar({required String token}) async {
    final response = await _apiService.get('/profile', token: token);

    return _apiService.decodeModel(response, Profile.fromJson);
  }

  Future<List<DocumentType>> consultarTiposDocumento({
    required String token,
  }) async {
    final response = await _apiService.get(
      '/profile/document-types',
      token: token,
    );

    return _apiService.decodeList(
      response,
      DocumentType.fromJson,
      key: 'tipos_documento',
    );
  }

  Future<Profile> actualizar({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiService.put(
      '/profile',
      token: token,
      body: data,
    );

    return _apiService.decodeModel(response, Profile.fromJson);
  }
}
