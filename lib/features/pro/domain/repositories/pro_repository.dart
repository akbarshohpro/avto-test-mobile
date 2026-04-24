abstract class ProRepository {
  Future<bool> isPro();
  Future<void> checkProStatus();
  Future<void> sendReceipt({
    required String filePath,
    required String userId,
    required String email,
  });
}
