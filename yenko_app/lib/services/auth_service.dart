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

  List<String> get roles {
    final values = _user?['roles'];
    if (values is! List) return [];
    return values.map((value) => value.toString()).toList();
  }

  bool get isDriver => roles.contains('driver');

  Future<void> restoreSession() async {
    _token = await _storage.read(key: AppConstants.authTokenKey);
    _apiService.setToken(_token);

    if (!isAuthenticated) return;

    try {
      await refreshUser();
    } catch (_) {
      // Keep the saved session if the server is temporarily unavailable.
      // Clear it only when the server confirms the token is unauthorized.
    }
  }

  Future<Map<String, dynamic>> refreshUser() async {
    final response = await _apiService.get('/auth/me');
    final responseData = Map<String, dynamic>.from(response as Map);
    final data = Map<String, dynamic>.from(responseData['data'] as Map);

    _user = Map<String, dynamic>.from(data['user'] as Map);
    return _user!;
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {'login': login, 'password': password},
    );

    final data = Map<String, dynamic>.from(response['data'] as Map);
    _token = data['token'] as String;
    _user = Map<String, dynamic>.from(data['user'] as Map);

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
        // Local logout must succeed even if the API is unavailable.
      }
    }

    _token = null;
    _user = null;
    _apiService.setToken(null);

    await _storage.delete(key: AppConstants.authTokenKey);
  }
}
