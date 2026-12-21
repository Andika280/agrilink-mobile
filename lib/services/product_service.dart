import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _api = ApiService();

  /// Mengambil daftar produk dari GET /produk (mendukung filter search & kategori)
  Future<List<ProductModel>> getProducts({
    String? search,
    String? kategori,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (kategori != null && kategori.trim().isNotEmpty && kategori != 'Semua') {
      queryParams['kategori'] = kategori.trim();
    }

    final res = await _api.get(
      '/produk',
      queryParams: queryParams,
      withAuth: false,
    );

    if (res.success && res.data is List) {
      final List<ProductModel> products = [];
      for (final item in res.data) {
        if (item is Map<String, dynamic>) {
          products.add(ProductModel.fromJson(item));
        }
      }
      return products;
    }
    return [];
  }

  /// POST /produk (multipart/form-data)
  Future<ApiResponse> tambahProduk({
    required String namaProduk,
    required String kategori,
    required String harga,
    required String stok,
    required String deskripsi,
    int? userId,
    XFile? fotoFile,
  }) async {
    final fields = <String, String>{
      'nama_produk': namaProduk,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
    };
    if (userId != null) {
      fields['user_id'] = userId.toString();
    }

    return await _api.postMultipart(
      '/produk',
      fields: fields,
      imageFile: fotoFile,
      fileField: 'foto',
      withAuth: true,
    );
  }

  /// POST /produk/{id} dengan _method: PUT (multipart/form-data)
  Future<ApiResponse> updateProduk({
    required int id,
    required String namaProduk,
    required String kategori,
    required String harga,
    required String stok,
    required String deskripsi,
    XFile? fotoFile,
  }) async {
    final fields = <String, String>{
      '_method': 'PUT',
      'nama_produk': namaProduk,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
    };

    return await _api.postMultipart(
      '/produk/$id',
      fields: fields,
      imageFile: fotoFile,
      fileField: 'foto',
      withAuth: true,
    );
  }

  /// DELETE /produk/{id}
  Future<ApiResponse> hapusProduk(int id) async {
    return await _api.delete('/produk/$id', withAuth: true);
  }
}