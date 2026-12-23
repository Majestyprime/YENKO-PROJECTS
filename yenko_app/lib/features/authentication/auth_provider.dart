import 'package:flutter/foundation.dart';

import '../../core/exceptions/api_exception.dart';
import '../../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this.authService);

  final AuthService authService;

  bool isLoading = false;
  String? errorMessage;

  Future<bool> login({
    required String login,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await authService.login(login: login, password: password);
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      isLoading = false;
      errorMessage = error.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await authService.logout();
    notifyListeners();
  }
}
