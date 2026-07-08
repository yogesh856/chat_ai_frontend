import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';
import '../../../core/storage/secure_storage.dart';

// Repository provider
final authRepositoryProvider = Provider((ref) => AuthRepository());

// Auth state
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final String? email;
  final String? role;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.email,
    this.role,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? email,
    String? role,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      email: email ?? this.email,
      role: role ?? this.role,
      error: error,
    );
  }

  bool get isAdmin => role == 'Admin';
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final isLoggedIn = await _repository.isLoggedIn();
    if (isLoggedIn) {
      final email = await SecureStorage.getEmail();
      final role = await SecureStorage.getRole();
      state = AuthState(
        status: AuthStatus.authenticated,
        email: email,
        role: role,
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final response = await _repository.login(
        LoginRequest(email: email, password: password),
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        email: response.email,
        role: response.role,
      );
    } catch (e) {
      String errorMsg = 'Login failed';
      if (e is Exception) {
        errorMsg = e.toString().replaceAll('Exception: ', '');
      }
      state = AuthState(
        status: AuthStatus.error,
        error: errorMsg,
      );
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final response = await _repository.register(
        RegisterRequest(name: name, email: email, password: password),
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        email: response.email,
        role: response.role,
      );
    } catch (e) {
      String errorMsg = 'Registration failed';
      if (e is Exception) {
        errorMsg = e.toString().replaceAll('Exception: ', '');
      }
      state = AuthState(
        status: AuthStatus.error,
        error: errorMsg,
      );
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
