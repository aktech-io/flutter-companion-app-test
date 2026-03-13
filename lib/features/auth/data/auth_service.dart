import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/models/auth_models.dart';

class AuthService {
  final _client = DioClient.instance;

  Future<LoginResult> login(String login, String password) async {
    return _client.request(
      ApiEndpoints.login,
      method: 'POST',
      data: {'login': login, 'password': password},
      auth: false,
      fromJson: (data) => LoginResult.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<AuthResponse> verifyTotp(String tempToken, String code) async {
    return _client.request(
      ApiEndpoints.verifyTotp,
      method: 'POST',
      data: {'temp_token': tempToken, 'code': code},
      auth: false,
      fromJson: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> logout() async {
    try {
      await _client.request<dynamic>(
        ApiEndpoints.logout,
        method: 'POST',
      );
    } finally {
      await SecureStorage.clearTokens();
    }
  }

  Future<UserResponse> getMe() async {
    return _client.request(
      ApiEndpoints.me,
      fromJson: (data) => UserResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Login and store tokens
  Future<LoginResult> loginAndStore(String login, String password) async {
    final result = await this.login(login, password);
    if (result.authResponse != null) {
      await SecureStorage.setTokens(
        result.authResponse!.accessToken,
        result.authResponse!.refreshToken,
      );
    }
    return result;
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String eaEmployeeId,
    required String password,
  }) async {
    await _client.request<dynamic>(
      '/auth/register',
      method: 'POST',
      auth: false,
      data: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'ea_employee_id': eaEmployeeId,
        'password': password,
      },
    );
  }

  Future<void> verifyPhone(String code) async {
    await _client.request<dynamic>(
      '/auth/verify-phone',
      method: 'POST',
      data: {'code': code},
    );
  }

  /// Verify TOTP and store tokens
  Future<AuthResponse> verifyTotpAndStore(
      String tempToken, String code) async {
    final result = await verifyTotp(tempToken, code);
    await SecureStorage.setTokens(result.accessToken, result.refreshToken);
    return result;
  }
}
