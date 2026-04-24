import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_providers.dart';
import 'package:avtotest/features/pro/domain/repositories/pro_repository.dart';
import 'package:avtotest/features/pro/data/repositories/pro_repository_impl.dart';

final proRepositoryProvider = Provider<ProRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProRepositoryImpl(prefs);
});

class ProNotifier extends Notifier<bool> {
  ProRepository get _repository => ref.read(proRepositoryProvider);

  @override
  bool build() {
    // Watch user ID - whenever it changes (login/logout), this provider will rebuild
    final userId = ref.watch(authProvider.select((s) => s.user?.id));

    if (userId != null) {
      Future.microtask(_init);
    }

    return false;
  }

  Future<void> _init() async {
    final isPro = await _repository.isPro();
    state = isPro;
    await checkStatus();
  }

  Future<void> checkStatus() async {
    await _repository.checkProStatus();
    state = await _repository.isPro();
  }

  Future<void> uploadReceipt(String filePath) async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    await _repository.sendReceipt(
      filePath: filePath,
      userId: user.id,
      email: user.username,
    );
  }
}

final proProvider = NotifierProvider<ProNotifier, bool>(() {
  return ProNotifier();
});
