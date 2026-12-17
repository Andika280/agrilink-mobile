import 'api_service.dart';

class Modul3Service {
  final ApiService _api = ApiService();

  /// GET /api/home (Ringkasan dashboard, cuaca default, dan produk unggulan)
  Future<ApiResponse> getHomeSummary({String kota = 'Bandung'}) async {
    return await _api.get('/home', queryParams: {'kota': kota}, withAuth: true);
  }

  /// GET /api/cuaca?kota=...
  Future<ApiResponse> getCuaca(String kota) async {
    return await _api.get(
      '/cuaca',
      queryParams: {'kota': kota},
      withAuth: false,
    );
  }

  /// GET /api/cuaca/prakiraan?kota=...
  Future<ApiResponse> getPrakiraan(String kota) async {
    return await _api.get(
      '/cuaca/prakiraan',
      queryParams: {'kota': kota},
      withAuth: false,
    );
  }

  /// GET /api/profil
  Future<ApiResponse> getProfil() async {
    return await _api.get('/profil', withAuth: true);
  }

  /// PUT /api/profil
  Future<ApiResponse> updateProfil({
    required String name,
    required String email,
    String? noHp,
    String? alamat,
  }) async {
    return await _api.put(
      '/profil',
      body: {
        'name': name,
        'email': email,
        if (noHp != null) 'no_wa': noHp,
        if (alamat != null) 'alamat': alamat,
      },
      withAuth: true,
    );
  }

  /// PUT /api/profil/password
  Future<ApiResponse> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    return await _api.put(
      '/profil/password',
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      },
      withAuth: true,
    );
  }
}
