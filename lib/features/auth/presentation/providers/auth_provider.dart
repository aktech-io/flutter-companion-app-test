import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/auth_service.dart';
import '../../domain/models/auth_models.dart';

/// Auth state
class AuthState {
  final UserResponse? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserResponse? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState(isLoading: true)) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final token = await SecureStorage.getAccessToken();
    if (token == null) {
      state = const AuthState();
      return;
    }
    try {
      final user = await _authService.getMe();
      state = AuthState(user: user);
    } catch (_) {
      await SecureStorage.clearTokens();
      state = const AuthState();
    }
  }

  Future<LoginResult> login(String login, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authService.loginAndStore(login, password);
      if (result.authResponse != null) {
        state = AuthState(user: result.authResponse!.user);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> verifyTotp(String tempToken, String code) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _authService.verifyTotpAndStore(tempToken, code);
      state = AuthState(user: result.user);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {
      await SecureStorage.clearTokens();
    }
    state = const AuthState();
  }

  void setUser(UserResponse user) {
    state = AuthState(user: user);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String eaEmployeeId,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.register(
        fullName: fullName,
        email: email,
        phone: phone,
        eaEmployeeId: eaEmployeeId,
        password: password,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> verifyPhone(String code) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.verifyPhone(code);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
