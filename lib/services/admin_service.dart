import '../models/user_model.dart';
import 'api_service.dart';

class AdminService {
  final ApiService _api = ApiService();

  /// GET /admin/petani
  Future<List<UserModel>> getPetaniList() async {
    final res = await _api.get('/admin/petani', withAuth: true);

    if (res.success && res.data is List) {
      final List<UserModel> listPetani = [];
      for (final item in res.data) {
        if (item is Map<String, dynamic>) {
          listPetani.add(UserModel.fromJson(item));
        }
      }
      return listPetani;
    }

    return [];
  }

  /// POST /admin/petani
  Future<ApiResponse> tambahPetani({
    required String name,
    required String email,
    required String noWa,
    required String alamat,
    required String password,
  }) async {
    return await _api.post(
      '/admin/petani',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'no_wa': noWa.trim(),
        'alamat': alamat.trim().isEmpty ? '-' : alamat.trim(),
        'role': 'petani',
        'password': password,
      },
      withAuth: true,
    );
  }

  /// PUT /admin/petani/{id}
  Future<ApiResponse> updatePetani({
    required int id,
    required String name,
    required String email,
    required String noWa,
    required String alamat,
    String? password,
  }) async {
    final Map<String, dynamic> body = {
      'name': name.trim(),
      'email': email.trim(),
      'no_wa': noWa.trim(),
      'alamat': alamat.trim().isEmpty ? '-' : alamat.trim(),
      'role': 'petani',
    };

    if (password != null && password.trim().isNotEmpty) {
      body['password'] = password.trim();
    }

    return await _api.put(
      '/admin/petani/$id',
      body: body,
      withAuth: true,
    );
  }

  /// DELETE /admin/petani/{id}
  Future<ApiResponse> hapusPetani(int id) async {
    return await _api.delete('/admin/petani/$id', withAuth: true);
  }
}