import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/auth/domain/entities/user.dart';
import 'package:avtotest/features/auth/domain/repositories/auth_repository.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_providers.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    Future.microtask(_init);
    return const AuthState(isLoading: true);
  }

  Future<void> _init() async {
    final user = await _repository.getAuthenticatedUser();
    state = state.copyWith(user: user, isLoading: false);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.login(
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        final user = await _repository.getAuthenticatedUser();
        state = state.copyWith(user: user, isLoading: false);
      } else {
        print('LOGIN FAILED: ${response['error']}');
        state = state.copyWith(
          isLoading: false,
          error: response['error'] ?? 'Login failed',
        );
      }
    } catch (e) {
      print('LOGIN EXCEPTION: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> register(String email, String password, String language) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.register(
        email: email,
        password: password,
        language: language,
      );

      if (response['success'] == true) {
        await login(email, password);
      } else {
        print('REGISTER FAILED: ${response['error']}');
        state = state.copyWith(
          isLoading: false,
          error: response['error'] ?? 'Registration failed',
        );
      }
    } catch (e) {
      print('REGISTER EXCEPTION: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState();
  }

  Future<void> setLanguage(String lang) async {
    await _repository.setLanguage(lang);
    if (state.user != null) {
      state = state.copyWith(
        user: User(
          id: state.user!.id,
          username: state.user!.username,
          language: lang,
        ),
      );
    }
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true);
    await _repository.deleteAccount();
    state = const AuthState();
  }

  Future<Map<String, dynamic>> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.resetPassword(email);
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyResetOtp(
      {required String email, required String token}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result =
          await _repository.verifyResetOtp(email: email, token: token);
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> sendOtpCode(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.sendOtpCode(email);
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyLoginOtp(
      {required String email, required String token}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result =
          await _repository.verifyLoginOtp(email: email, token: token);
      
      if (result['success'] == true) {
        // We need to trigger the user state update
        final user = await _repository.getAuthenticatedUser();
        state = state.copyWith(user: user, isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return {'success': false, 'error': e.toString()};
    }
  }
}
