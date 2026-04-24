import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:avtotest/features/auth/domain/entities/user.dart';
import 'package:avtotest/features/auth/domain/repositories/auth_repository.dart';
import 'package:avtotest/features/auth/data/data_sources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;
  final SupabaseClient _supabase = Supabase.instance.client;

  AuthRepositoryImpl({required AuthLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  @override
  Future<bool> isLoggedIn() async {
    return _localDataSource.isLoggedIn();
  }

  @override
  Future<User?> getAuthenticatedUser() async {
    final id = _localDataSource.getUserId();
    final username = _localDataSource.getUsername();
    final language = _localDataSource.getLanguage();

    if (id != null && username != null) {
      return User(id: id, username: username, language: language);
    }
    return null;
  }

  @override
  Future<String> getLanguage() async {
    return _localDataSource.getLanguage();
  }

  @override
  Future<void> setLanguage(String lang) async {
    await _localDataSource.setLanguage(lang);
  }

  @override
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String language,
  }) async {
    try {
      // 1. Sign up with Supabase Auth
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        return {'success': false, 'error': 'Registration failed'};
      }

      final uid = authResponse.user!.id;

      // 2. Insert or Update profiles table
      // We use upsert by email to handle cases where profile might already exist
      await _supabase.from('profiles').upsert({
        'id': uid, // We try to use the auth UID
        'email': email,
        'password':
            password, // Still keeping it for legacy or cleartext recovery if needed
        'is_pro': false,
      });

      await _localDataSource.saveUser(
        id: uid,
        username: email,
        language: language,
      );

      return {'success': true};
    } on AuthException catch (e) {
      print('REGISTER AUTH ERROR: ${e.message}');
      if (e.message.contains('already registered') ||
          e.message.contains('already exists')) {
        return {'success': false, 'error': 'auth.errors.email_already_exists'};
      }
      return {'success': false, 'error': e.message};
    } on PostgrestException catch (e) {
      print('REGISTER DB ERROR: ${e.code} - ${e.message}');
      if (e.code == '23505') {
        return {'success': false, 'error': 'auth.errors.email_already_exists'};
      }
      return {'success': false, 'error': e.message};
    } catch (e) {
      print('REGISTER ERROR: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Try modern Supabase Auth first
      try {
        final authResponse = await _supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (authResponse.user != null) {
          final uid = authResponse.user!.id;
          await _localDataSource.saveUser(
            id: uid,
            username: email,
            language: 'uz', // Default, we can fetch from profile if needed
          );
          return {'success': true};
        }
      } on AuthException catch (e) {
        print('MODERN LOGIN FAILED: ${e.message}. Trying legacy...');
        // If it's just invalid credentials, we move on to legacy check
      }

      // 2. Legacy check (Lazy Migration)
      final legacyUser = await _supabase
          .from('profiles')
          .select()
          .eq('email', email)
          .eq('password', password)
          .maybeSingle();

      if (legacyUser != null) {
        print('LEGACY USER FOUND! Migrating to Auth...');

        // Migrate to Supabase Auth
        final signUpResponse = await _supabase.auth.signUp(
          email: email,
          password: password,
        );

        if (signUpResponse.user != null) {
          final newUid = signUpResponse.user!.id;

          // Update the old profile to link it to the new UID if possible
          // Note: This might require table changes if ID was integer.
          // We'll try to update by email.
          await _supabase
              .from('profiles')
              .update({'id': newUid})
              .eq('email', email);

          await _localDataSource.saveUser(
            id: newUid,
            username: email,
            language: 'uz',
          );
          return {'success': true};
        }
      }

      return {'success': false, 'error': 'auth.errors.invalid_email_password'};
    } catch (e) {
      print('LOGIN ERROR: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: 'uz.avtotest.pro://reset-password',
      );
      return {'success': true};
    } on AuthException catch (e) {
      return {'success': false, 'error': e.message};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> verifyResetOtp({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.recovery,
      );

      if (response.user != null) {
        return {'success': true};
      }
      return {'success': false, 'error': 'auth.errors.invalid_otp'.tr()};
    } catch (e) {
      return {'success': false, 'error': _mapAuthException(e)};
    }
  }

  String _mapAuthException(Object e) {
    if (e is AuthException) {
      final msg = e.message.toLowerCase();
      if (msg.contains('too many requests') || 
          (msg.contains('security purposes') && msg.contains('after'))) {
        return 'auth.errors.too_many_requests'.tr();
      }
      if (msg.contains('invalid login credentials')) return 'auth.errors.invalid_email_password'.tr();
      if (msg.contains('otp expired') || 
          (msg.contains('token') && msg.contains('expired')) ||
          msg.contains('invalid token') || 
          msg.contains('incorrect code') ||
          msg.contains('token is invalid')) {
        return 'auth.errors.invalid_otp'.tr();
      }
      if (msg.contains('email not confirmed')) return 'auth.errors.email_not_confirmed'.tr();
      return e.message;
    }
    final error = e.toString().toLowerCase();
    if (error.contains('network') || error.contains('socketexception'))
      return 'auth.errors.network_error'.tr();
    return e.toString();
  }

  @override
  Future<Map<String, dynamic>> sendOtpCode(String email) async {
    try {
      await _supabase.auth.signInWithOtp(email: email, shouldCreateUser: true);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'error': _mapAuthException(e)};
    }
  }

  @override
  Future<Map<String, dynamic>> verifyLoginOtp({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.magiclink,
      );

      if (response.user != null) {
        final uid = response.user!.id;

        await _supabase.from('profiles').upsert({
          'id': uid,
          'email': email,
          'is_pro': false,
        }, onConflict: 'email');

        await _localDataSource.saveUser(
          id: uid,
          username: email,
          language: 'uz',
        );

        return {'success': true};
      }
      return {'success': false, 'error': 'auth.errors.invalid_otp'.tr()};
    } catch (e) {
      return {'success': false, 'error': _mapAuthException(e)};
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      print('SIGNOUT ERROR: $e');
    }
    await _localDataSource.clear();
  }

  @override
  Future<void> deleteAccount() async {
    final userId = _localDataSource.getUserId();
    if (userId != null) {
      try {
        await _supabase.from('profiles').delete().eq('id', userId);
        // Auth user deletion would require admin privileges or a function
      } catch (e) {
        print('DELETE ACCOUNT DB ERROR: $e');
      }
    }
    await logout();
  }
}
