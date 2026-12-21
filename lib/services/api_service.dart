import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ApiResponse {
  final bool success;
  final int statusCode;
  final String message;
  final dynamic data;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });
}

class ApiService {
  static const String tokenKey = 'token';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Map<String, String> _buildHeaders(String? token, {bool isJson = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    if (queryParams != null && queryParams.isNotEmpty) {
      final filtered = <String, String>{};
      queryParams.forEach((key, value) {
        if (value.trim().isNotEmpty) {
          filtered[key] = value.trim();
        }
      });
      if (filtered.isNotEmpty) {
        return uri.replace(queryParameters: filtered);
      }
    }
    return uri;
  }

  ApiResponse _parseResponse(http.Response response) {
    dynamic jsonBody;
    try {
      jsonBody = response.body.isNotEmpty ? jsonDecode(response.body) : {};
    } catch (_) {
      jsonBody = {'message': 'Respons server tidak valid (${response.statusCode})'};
    }

    final isOk = response.statusCode >= 200 && response.statusCode < 300;
    String msg = '';

    if (jsonBody is Map<String, dynamic>) {
      msg = (jsonBody['message'] ?? '').toString();
      if (jsonBody['errors'] is Map<String, dynamic>) {
        final errors = jsonBody['errors'] as Map<String, dynamic>;
        final firstErr = errors.values.first;
        if (firstErr is List && firstErr.isNotEmpty) {
          msg = firstErr.first.toString();
        }
      }
    }

    if (msg.isEmpty) {
      msg = isOk ? 'Berhasil' : 'Terjadi kesalahan (${response.statusCode})';
    }

    final bool success =
        jsonBody is Map<String, dynamic> && jsonBody.containsKey('success')
            ? (jsonBody['success'] == true && isOk)
            : isOk;

    final dynamic payload =
        jsonBody is Map<String, dynamic> && jsonBody.containsKey('data')
            ? jsonBody['data']
            : jsonBody;

    return ApiResponse(
      success: success,
      statusCode: response.statusCode,
      message: msg,
      data: payload,
    );
  }

  Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool withAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      final token = withAuth ? await getToken() : null;
      final response = await http
          .get(uri, headers: _buildHeaders(token))
          .timeout(const Duration(seconds: 15));
      return _parseResponse(response);
    } on SocketException {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Tidak dapat terhubung ke server Laravel.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Gagal memuat data: $e',
      );
    }
  }

  Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final token = withAuth ? await getToken() : null;
      final response = await http
          .post(
            uri,
            headers: _buildHeaders(token),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(response);
    } on SocketException {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Koneksi ke server Laravel gagal.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Terjadi kesalahan: $e',
      );
    }
  }

  Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final token = withAuth ? await getToken() : null;
      final response = await http
          .put(
            uri,
            headers: _buildHeaders(token),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
      return _parseResponse(response);
    } on SocketException {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Koneksi ke server Laravel gagal.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Terjadi kesalahan: $e',
      );
    }
  }

  Future<ApiResponse> delete(
    String endpoint, {
    bool withAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final token = withAuth ? await getToken() : null;
      final response = await http
          .delete(uri, headers: _buildHeaders(token))
          .timeout(const Duration(seconds: 15));
      return _parseResponse(response);
    } on SocketException {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Koneksi ke server Laravel gagal.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Terjadi kesalahan: $e',
      );
    }
  }

  Future<ApiResponse> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    XFile? imageFile,
    String fileField = 'foto',
    bool withAuth = true,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final token = withAuth ? await getToken() : null;
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(_buildHeaders(token, isJson: false));
      request.fields.addAll(fields);

      if (imageFile != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            await imageFile.readAsBytes(),
            filename: imageFile.name.isNotEmpty ? imageFile.name : 'foto.jpg',
          ),
        );
      }

      final streamed =
          await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      return _parseResponse(response);
    } on SocketException {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Koneksi gagal saat mengunggah foto.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Gagal mengunggah data: $e',
      );
    }
  }
}