import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class PetaniProdukListResult {
  final bool success;
  final String message;
  final List<ProductModel> items;

  const PetaniProdukListResult({
    required this.success,
    required this.message,
    this.items = const [],
  });
}

class PetaniProdukActionResult {
  final bool success;
  final String message;
  final ProductModel? item;

  const PetaniProdukActionResult({
    required this.success,
    required this.message,
    this.item,
  });
}

class PetaniProdukService {
  static const String baseUrl = 'https://agrilinkid.sikc.my.id/api';
  static const Duration _timeout = Duration(seconds: 20);
  static const int _maxImageBytes = 2 * 1024 * 1024;

  // Cocokkan path route dan nama field file dengan routes/api.php dan controller backend.
  static const String _productsPath = '/petani/produk';
  static const String _imageFieldName = 'foto';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? prefs.getString('token');
    if (token == null || token.trim().isEmpty) return null;
    return token.trim();
  }

  Map<String, String> _buildHeaders({String? token}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<PetaniProdukListResult> getMyProducts({
    String? kategori,
    String? search,
  }) async {
    final token = await _getToken();
    if (token == null) {
      return const PetaniProdukListResult(
        success: false,
        message: 'Silakan login terlebih dahulu.',
      );
    }

    final queryParams = <String, String>{};
    final cleanKategori = kategori?.trim() ?? '';
    final cleanSearch = search?.trim() ?? '';

    if (cleanKategori.isNotEmpty && cleanKategori.toLowerCase() != 'semua') {
      queryParams['kategori'] = cleanKategori;
    }
    if (cleanSearch.isNotEmpty) {
      queryParams['search'] = cleanSearch;
    }

    final uri = Uri.parse('$baseUrl$_productsPath')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    try {
      final response = await http
          .get(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body = decoded is Map<String, dynamic>
          ? decoded
          : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return PetaniProdukListResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            'Gagal memuat daftar produk panen.',
          ),
        );
      }

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (body != null) {
        final dataField = body['data'];
        if (dataField is List) {
          rawList = dataField;
        } else if (dataField is Map && dataField['data'] is List) {
          rawList = dataField['data'] as List<dynamic>;
        } else if (body['products'] is List) {
          rawList = body['products'] as List<dynamic>;
        } else if (body['items'] is List) {
          rawList = body['items'] as List<dynamic>;
        }
      }

      final items = rawList
          .whereType()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final msg = body?['message']?.toString().trim() ?? '';
      return PetaniProdukListResult(
        success: true,
        message: msg.isNotEmpty ? msg : 'Daftar produk berhasil dimuat.',
        items: items,
      );
    } on TimeoutException {
      return const PetaniProdukListResult(
        success: false,
        message: 'Koneksi ke server melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const PetaniProdukListResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return PetaniProdukListResult(
        success: false,
        message: 'Gagal memuat daftar produk: $e',
      );
    }
  }

  Future<PetaniProdukActionResult> createProduct({
    required String namaProduk,
    required String kategori,
    required String harga,
    required String stok,
    String? deskripsi,
    XFile? imageFile,
  }) {
    return _saveProduct(
      isUpdate: false,
      namaProduk: namaProduk,
      kategori: kategori,
      harga: harga,
      stok: stok,
      deskripsi: deskripsi,
      imageFile: imageFile,
    );
  }

  Future<PetaniProdukActionResult> updateProduct({
    required int id,
    required String namaProduk,
    required String kategori,
    required String harga,
    required String stok,
    String? deskripsi,
    XFile? imageFile,
  }) {
    return _saveProduct(
      isUpdate: true,
      id: id,
      namaProduk: namaProduk,
      kategori: kategori,
      harga: harga,
      stok: stok,
      deskripsi: deskripsi,
      imageFile: imageFile,
    );
  }

  Future<PetaniProdukActionResult> _saveProduct({
    required bool isUpdate,
    int? id,
    required String namaProduk,
    required String kategori,
    required String harga,
    required String stok,
    String? deskripsi,
    XFile? imageFile,
  }) async {
    final token = await _getToken();
    if (token == null) {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Silakan login terlebih dahulu.',
      );
    }

    final uri = Uri.parse(
      isUpdate ? '$baseUrl$_productsPath/$id' : '$baseUrl$_productsPath',
    );

    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_buildHeaders(token: token));

      if (isUpdate) {
        request.fields['_method'] = 'PUT';
      }

      request.fields['nama_produk'] = namaProduk.trim();
      request.fields['kategori'] = kategori.trim();
      request.fields['harga'] = harga.trim();
      request.fields['stok'] = stok.trim();

      final cleanDeskripsi = deskripsi?.trim() ?? '';
      if (isUpdate || cleanDeskripsi.isNotEmpty) {
        request.fields['deskripsi'] = cleanDeskripsi;
      }

      if (imageFile != null) {
        final fileSize = await imageFile.length();
        if (fileSize > _maxImageBytes) {
          return const PetaniProdukActionResult(
            success: false,
            message: 'Ukuran foto maksimal 2 MB.',
          );
        }

        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            _imageFieldName,
            bytes,
            filename: _resolveFilename(imageFile),
          ),
        );
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed)
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body = decoded is Map<String, dynamic>
          ? decoded
          : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return PetaniProdukActionResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            isUpdate
                ? 'Gagal memperbarui produk panen.'
                : 'Gagal menambahkan produk panen.',
          ),
        );
      }

      ProductModel? savedItem;
      final dataField = body?['data'];
      if (dataField is Map) {
        savedItem = ProductModel.fromJson(Map<String, dynamic>.from(dataField));
      }

      final msg = body?['message']?.toString().trim() ?? '';
      return PetaniProdukActionResult(
        success: true,
        message: msg.isNotEmpty
            ? msg
            : (isUpdate
                  ? 'Produk panen berhasil diperbarui.'
                  : 'Produk panen berhasil dipublikasikan.'),
        item: savedItem,
      );
    } on TimeoutException {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Proses upload melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return PetaniProdukActionResult(
        success: false,
        message: 'Terjadi kesalahan saat menyimpan produk: $e',
      );
    }
  }

  Future<PetaniProdukActionResult> deleteProduct(int id) async {
    final token = await _getToken();
    if (token == null) {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Silakan login terlebih dahulu.',
      );
    }

    final uri = Uri.parse('$baseUrl$_productsPath/$id');

    try {
      final response = await http
          .delete(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body = decoded is Map<String, dynamic>
          ? decoded
          : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return PetaniProdukActionResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            'Gagal menghapus produk panen.',
          ),
        );
      }

      final msg = body?['message']?.toString().trim() ?? '';
      return PetaniProdukActionResult(
        success: true,
        message: msg.isNotEmpty ? msg : 'Produk panen berhasil dihapus.',
      );
    } on TimeoutException {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Koneksi ke server melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const PetaniProdukActionResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return PetaniProdukActionResult(
        success: false,
        message: 'Gagal menghapus produk: $e',
      );
    }
  }

  String _resolveFilename(XFile file) {
    final name = file.name.trim();
    if (name.isNotEmpty) return name;
    return 'produk.jpg';
  }

  dynamic _tryDecodeJson(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  String _extractErrorMessage(
    int statusCode,
    Map<String, dynamic>? body,
    String fallback,
  ) {
    if (statusCode == 401) {
      return 'Sesi login berakhir atau belum login. Silakan login ulang.';
    }
    if (statusCode == 403) {
      return 'Akses ditolak. Kamu tidak memiliki izin untuk aksi ini.';
    }
    if (statusCode == 404) {
      return 'Data produk tidak ditemukan.';
    }
    if (body != null) {
      final errors = body['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            final first = value.first?.toString().trim() ?? '';
            if (first.isNotEmpty) return first;
          } else if (value != null && value.toString().trim().isNotEmpty) {
            return value.toString().trim();
          }
        }
      }
      final msg = body['message']?.toString().trim() ?? '';
      if (msg.isNotEmpty) return msg;
    }
    return fallback;
  }
}
