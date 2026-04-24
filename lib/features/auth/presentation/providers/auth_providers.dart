import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:avtotest/features/auth/data/data_sources/auth_local_data_source.dart';
import 'package:avtotest/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:avtotest/features/auth/domain/repositories/auth_repository.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_notifier.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthLocalDataSource(prefs);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final local = ref.watch(authLocalDataSourceProvider);

  return AuthRepositoryImpl(
    localDataSource: local,
  );
});

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
