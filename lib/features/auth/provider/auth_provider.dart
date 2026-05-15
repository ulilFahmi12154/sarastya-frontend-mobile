import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required TokenStorage tokenStorage,
  }) : _authService = authService,
       _tokenStorage = tokenStorage;

  final AuthService _authService;
  final TokenStorage _tokenStorage;

  String? token;
  String? email;
  bool isLoading = false;
  String? errorMessage;

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  Future<void> checkAuth() async {
    isLoading = true;
    errorMessage = null;

    token = await _tokenStorage.getToken();
    email = await _tokenStorage.getEmail();

    isLoading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(email: email, password: password);
      await _tokenStorage.clearSession();
      token = null;
      this.email = null;
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    return _authenticate(
      () => _authService.login(email: email, password: password),
    );
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    token = null;
    email = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> _authenticate(Future<AuthSession> Function() request) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final session = await request();
      token = session.token;
      email = session.email;
      await _tokenStorage.saveToken(session.token);
      if (session.email.isNotEmpty) {
        await _tokenStorage.saveEmail(session.email);
      }
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) {
    if (error is AppException) return error.message;
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
