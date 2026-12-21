import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/edukasi_models.dart';
import '../models/user_model.dart';

class EdukasiListResult {
  final bool success;
  final String message;
  final List<EdukasiModel> items;

  const EdukasiListResult({
    required this.success,
    required this.message,
    this.items = const [],
  });
}

class EdukasiDetailResult {
  final bool success;
  final String message;
  final EdukasiModel? item;

  const EdukasiDetailResult({
    required this.success,
    required this.message,
    this.item,
  });
}

class EdukasiActionResult {
  final bool success;
  final String message;
  final EdukasiModel? item;

  const EdukasiActionResult({
    required this.success,
    required this.message,
    this.item,
  });
}

class EdukasiService {
  static const String baseUrl = 'https://agrilinkid.sikc.my.id/api';
  static const Duration _timeout = Duration(seconds: 20);

  // Sesuaikan dengan nama field upload file di EdukasiController backend.
  static const String _imageFieldName = 'foto';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? prefs.getString('token');
    if (token == null || token.trim().isEmpty) return null;
    return token.trim();
  }

  Map<String, String> _buildHeaders({String? token}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<UserModel?> getCurrentUser() async {
    final token = await _getToken();
    if (token == null) return null;

    final uri = Uri.parse('$baseUrl/user');

    try {
      final response = await http
          .get(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = _tryDecodeJson(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      Map<String, dynamic>? rawUser;
      if (decoded['data'] is Map) {
        rawUser = Map<String, dynamic>.from(decoded['data'] as Map);
      } else if (decoded['user'] is Map) {
        rawUser = Map<String, dynamic>.from(decoded['user'] as Map);
      } else if (decoded.containsKey('id') || decoded.containsKey('email')) {
        rawUser = decoded;
      }

      if (rawUser == null) return null;
      return UserModel.fromJson(rawUser);
    } on TimeoutException {
      return null;
    } on http.ClientException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<EdukasiListResult> getEdukasiList({
    String? kategori,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    final cleanKategori = kategori?.trim() ?? '';
    final cleanSearch = search?.trim() ?? '';

    if (cleanKategori.isNotEmpty && cleanKategori.toLowerCase() != 'semua') {
      queryParams['kategori'] = cleanKategori;
    }
    if (cleanSearch.isNotEmpty) {
      queryParams['search'] = cleanSearch;
    }

    final uri = Uri.parse('$baseUrl/edukasi').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    try {
      final token = await _getToken();
      final response = await http
          .get(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body =
          decoded is Map<String, dynamic> ? decoded : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return EdukasiListResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            'Gagal memuat daftar materi edukasi.',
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
        } else if (body['items'] is List) {
          rawList = body['items'] as List<dynamic>;
        }
      }

      final items = rawList
          .whereType()
          .map((e) => EdukasiModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final msg = body?['message']?.toString().trim() ?? '';
      return EdukasiListResult(
        success: true,
        message: msg.isNotEmpty ? msg : 'Daftar materi berhasil dimuat.',
        items: items,
      );
    } on TimeoutException {
      return const EdukasiListResult(
        success: false,
        message: 'Koneksi ke server melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const EdukasiListResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return EdukasiListResult(
        success: false,
        message: 'Gagal memuat daftar materi: $e',
      );
    }
  }

  Future<EdukasiDetailResult> getEdukasiDetail(int id) async {
    final uri = Uri.parse('$baseUrl/edukasi/$id');

    try {
      final token = await _getToken();
      final response = await http
          .get(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body =
          decoded is Map<String, dynamic> ? decoded : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return EdukasiDetailResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            'Gagal memuat detail materi edukasi.',
          ),
        );
      }

      Map<String, dynamic>? rawItem;
      if (body != null) {
        final dataField = body['data'];
        if (dataField is Map) {
          rawItem = Map<String, dynamic>.from(dataField);
        } else if (body.containsKey('id')) {
          rawItem = body;
        }
      }

      if (rawItem == null) {
        return const EdukasiDetailResult(
          success: false,
          message: 'Data detail materi tidak ditemukan.',
        );
      }

      final msg = body?['message']?.toString().trim() ?? '';
      return EdukasiDetailResult(
        success: true,
        message: msg.isNotEmpty ? msg : 'Detail materi berhasil dimuat.',
        item: EdukasiModel.fromJson(rawItem),
      );
    } on TimeoutException {
      return const EdukasiDetailResult(
        success: false,
        message: 'Koneksi ke server melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const EdukasiDetailResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return EdukasiDetailResult(
        success: false,
        message: 'Gagal memuat detail materi: $e',
      );
    }
  }

  Future<EdukasiActionResult> createEdukasi({
    required String judul,
    required String kategori,
    required String ringkasan,
    required String konten,
    required String penulis,
    String? sumber,
    String? videoUrl,
    XFile? imageXFile,
  }) {
    return _saveEdukasi(
      isUpdate: false,
      judul: judul,
      kategori: kategori,
      ringkasan: ringkasan,
      konten: konten,
      penulis: penulis,
      sumber: sumber,
      videoUrl: videoUrl,
      imageXFile: imageXFile,
    );
  }

  Future<EdukasiActionResult> updateEdukasi({
    required int id,
    required String judul,
    required String kategori,
    required String ringkasan,
    required String konten,
    required String penulis,
    String? sumber,
    String? videoUrl,
    XFile? imageXFile,
  }) {
    return _saveEdukasi(
      isUpdate: true,
      id: id,
      judul: judul,
      kategori: kategori,
      ringkasan: ringkasan,
      konten: konten,
      penulis: penulis,
      sumber: sumber,
      videoUrl: videoUrl,
      imageXFile: imageXFile,
    );
  }

  Future<EdukasiActionResult> _saveEdukasi({
    required bool isUpdate,
    int? id,
    required String judul,
    required String kategori,
    required String ringkasan,
    required String konten,
    required String penulis,
    String? sumber,
    String? videoUrl,
    XFile? imageXFile,
  }) async {
    final token = await _getToken();
    if (token == null) {
      return const EdukasiActionResult(
        success: false,
        message: 'Silakan login sebagai admin terlebih dahulu.',
      );
    }

    final uri = Uri.parse(
      isUpdate ? '$baseUrl/edukasi/$id' : '$baseUrl/edukasi',
    );

    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_buildHeaders(token: token));

      if (isUpdate) {
        request.fields['_method'] = 'PUT';
      }

      request.fields['judul'] = judul.trim();
      request.fields['kategori'] = kategori.trim();
      request.fields['ringkasan'] = ringkasan.trim();
      request.fields['konten'] = konten.trim();
      request.fields['penulis'] = penulis.trim();

      final cleanSumber = sumber?.trim() ?? '';
      final cleanVideoUrl = videoUrl?.trim() ?? '';
      if (isUpdate || cleanSumber.isNotEmpty) {
        request.fields['sumber'] = cleanSumber;
      }
      if (isUpdate || cleanVideoUrl.isNotEmpty) {
        request.fields['video_url'] = cleanVideoUrl;
      }

      if (imageXFile != null) {
        final bytes = await imageXFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            _imageFieldName,
            bytes,
            filename: _resolveFilename(imageXFile),
          ),
        );
      }

      final streamed = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamed).timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body =
          decoded is Map<String, dynamic> ? decoded : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return EdukasiActionResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            isUpdate
                ? 'Gagal memperbarui materi edukasi.'
                : 'Gagal menambahkan materi edukasi.',
          ),
        );
      }

      EdukasiModel? savedItem;
      final dataField = body?['data'];
      if (dataField is Map) {
        savedItem = EdukasiModel.fromJson(Map<String, dynamic>.from(dataField));
      }

      final msg = body?['message']?.toString().trim() ?? '';
      return EdukasiActionResult(
        success: true,
        message: msg.isNotEmpty
            ? msg
            : (isUpdate
                ? 'Materi edukasi berhasil diperbarui.'
                : 'Materi edukasi berhasil dipublikasikan.'),
        item: savedItem,
      );
    } on TimeoutException {
      return const EdukasiActionResult(
        success: false,
        message: 'Proses upload melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const EdukasiActionResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return EdukasiActionResult(
        success: false,
        message: 'Terjadi kesalahan saat menyimpan materi: $e',
      );
    }
  }

  Future<EdukasiActionResult> deleteEdukasi(int id) async {
    final token = await _getToken();
    if (token == null) {
      return const EdukasiActionResult(
        success: false,
        message: 'Silakan login sebagai admin terlebih dahulu.',
      );
    }

    final uri = Uri.parse('$baseUrl/edukasi/$id');

    try {
      final response = await http
          .delete(uri, headers: _buildHeaders(token: token))
          .timeout(_timeout);

      final decoded = _tryDecodeJson(response.body);
      final Map<String, dynamic>? body =
          decoded is Map<String, dynamic> ? decoded : null;
      final isHttpOk = response.statusCode >= 200 && response.statusCode < 300;
      final isApiFailed = body != null && body['success'] == false;

      if (!isHttpOk || isApiFailed) {
        return EdukasiActionResult(
          success: false,
          message: _extractErrorMessage(
            response.statusCode,
            body,
            'Gagal menghapus materi edukasi.',
          ),
        );
      }

      final msg = body?['message']?.toString().trim() ?? '';
      return EdukasiActionResult(
        success: true,
        message: msg.isNotEmpty ? msg : 'Materi edukasi berhasil dihapus.',
      );
    } on TimeoutException {
      return const EdukasiActionResult(
        success: false,
        message: 'Koneksi ke server melebihi batas waktu. Coba lagi.',
      );
    } on http.ClientException {
      return const EdukasiActionResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } catch (e) {
      return EdukasiActionResult(
        success: false,
        message: 'Gagal menghapus materi: $e',
      );
    }
  }

  String _resolveFilename(XFile file) {
    final rawName = file.name.trim().isNotEmpty
        ? file.name.trim()
        : file.path.split(RegExp(r'[/\\]')).last.trim();
    final cleanName = rawName.split('?').first;
    if (cleanName.contains('.')) {
      final ext = cleanName.split('.').last.toLowerCase();
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png') {
        return cleanName;
      }
    }
    if (file.mimeType?.toLowerCase() == 'image/png') {
      return 'cover.png';
    }
    return 'cover.jpg';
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
      return 'Akses ditolak. Fitur ini khusus admin.';
    }
    if (statusCode == 404) {
      return 'Materi edukasi tidak ditemukan.';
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