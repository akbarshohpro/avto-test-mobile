import 'package:avtotest/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<bool> isLoggedIn();
  Future<User?> getAuthenticatedUser();
  Future<String> getLanguage();
  Future<void> setLanguage(String lang);
  
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String language,
  });

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  });

  Future<void> logout();
  Future<void> deleteAccount();
  Future<Map<String, dynamic>> resetPassword(String email);
  Future<Map<String, dynamic>> verifyResetOtp({required String email, required String token});
  
  // New Passwordless Methods
  Future<Map<String, dynamic>> sendOtpCode(String email);
  Future<Map<String, dynamic>> verifyLoginOtp({required String email, required String token});
}
