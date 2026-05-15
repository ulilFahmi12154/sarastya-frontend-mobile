import '../../../core/constants/api_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';

class AuthService {
  AuthService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<AuthSession> register({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      body: {'email': email, 'password': password},
    );
    return AuthSession.fromResponse(response);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      body: {'email': email, 'password': password},
    );
    return AuthSession.fromResponse(response);
  }
}

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.token,
  });

  final String userId;
  final String email;
  final String token;

  factory AuthSession.fromResponse(dynamic response) {
    if (response is! Map<String, dynamic>) {
      throw AppException('Response login tidak valid.');
    }

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw AppException('Data login tidak ditemukan.');
    }

    final token = data['token']?.toString() ?? '';
    final email = data['email']?.toString() ?? '';
    final userId = data['userId']?.toString() ?? '';

    if (token.isEmpty) {
      throw AppException('Token autentikasi tidak ditemukan.');
    }

    return AuthSession(userId: userId, email: email, token: token);
  }
}
