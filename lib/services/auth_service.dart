import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;

  AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

class AuthService {
  static const String _userKey = 'user';
  final ApiService _api = ApiService();

  Future<AuthResult> login(String email, String password) async {
    final res = await _api.post(
      '/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
      withAuth: false,
    );

    if (res.success && res.data is Map<String, dynamic>) {
      final dataMap = res.data as Map<String, dynamic>;
      final String? token = dataMap['token']?.toString();
      final dynamic userJson = dataMap['user'];

      if (token != null && token.isNotEmpty && userJson is Map<String, dynamic>) {
        final user = UserModel.fromJson(userJson);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(ApiService.tokenKey, token);
        await prefs.setString(_userKey, jsonEncode(user.toJson()));

        return AuthResult(
          success: true,
          message: res.message,
          user: user,
        );
      }
    }

    return AuthResult(
      success: false,
      message: res.message.isNotEmpty
          ? res.message
          : 'Login gagal, periksa email & password.',
    );
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(ApiService.tokenKey);
    final rawUser = prefs.getString(_userKey);

    if (token == null || token.isEmpty || rawUser == null || rawUser.isEmpty) {
      return null;
    }

    try {
      final map = jsonDecode(rawUser) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateSavedUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout', withAuth: true);
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(ApiService.tokenKey);
      await prefs.remove(_userKey);
    }
  }
}