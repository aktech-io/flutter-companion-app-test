class ApiEndpoints {
  ApiEndpoints._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3001/api/v1',
  );

  // Auth
  static const login = '/auth/login';
  static const verifyTotp = '/auth/admin/verify-totp';
  static const refresh = '/auth/refresh';
  static const logout = '/auth/logout';
  static const forgotPassword = '/auth/forgot-password';
  static const resetPassword = '/auth/reset-password';
  static const me = '/auth/me';

  // Profile
  static const profile = '/me/profile';
  static const password = '/me/password';
  static const userStats = '/me/stats';

  // Courts
  static const courts = '/courts/';
  static String court(String id) => '/courts/$id';
}
