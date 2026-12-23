import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants/app_constants.dart';
import 'api_service.dart';

class AuthService {
  AuthService(this._apiService);

  final ApiService _apiService;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _token;
  Map<String, dynamic>? _user;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<void> restoreSession() async {
    _token = await _storage.read(key: AppConstants.authTokenKey);
    _apiService.setToken(_token);
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {'login': login, 'password': password},
    );

    final data = response['data'] as Map<String, dynamic>;
    _token = data['token'] as String;
    _user = data['user'] as Map<String, dynamic>;
    await _storage.write(
      key: AppConstants.authTokenKey,
      value: _token,
    );
    _apiService.setToken(_token);
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/register',
      data: {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    return Map<String, dynamic>.from(response as Map);
  }

  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    await _apiService.post(
      '/auth/otp/verify',
      data: {'phone': phone, 'otp': otp},
    );
  }

  Future<void> logout() async {
    if (isAuthenticated) {
      try {
        await _apiService.post('/auth/logout');
      } catch (_) {
        // A local logout must succeed even if the API is temporarily unavailable.
      }
    }
    _token = null;
    _user = null;
    _apiService.setToken(null);
    await _storage.delete(key: AppConstants.authTokenKey);
  }
}