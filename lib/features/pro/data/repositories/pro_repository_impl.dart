import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:avtotest/features/pro/domain/repositories/pro_repository.dart';

class ProRepositoryImpl implements ProRepository {
  final SharedPreferences _prefs;
  final SupabaseClient _supabase = Supabase.instance.client;

  ProRepositoryImpl(this._prefs);

  @override
  Future<bool> isPro() async {
    return _prefs.getBool('is_pro') ?? false;
  }

  @override
  Future<void> checkProStatus() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await _supabase
          .from('profiles')
          .select('is_pro')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        final status = response['is_pro'] == true;
        await _prefs.setBool('is_pro', status);
      } else {
        await _prefs.setBool('is_pro', false);
      }
    } catch (e) {
      print('PRO CHECK ERROR: $e');
    }
  }

  @override
  Future<void> sendReceipt({
    required String filePath,
    required String userId,
    required String email,
  }) async {
    try {
      // 1. Upload image to Supabase Storage
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
      final storagePath = '$userId/$fileName';
      final file = File(filePath);

      await _supabase.storage.from('receipts').upload(
            storagePath,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // 2. Get Public URL
      final imageUrl =
          _supabase.storage.from('receipts').getPublicUrl(storagePath);

      // 3. Insert into payment_requests table
      await _supabase.from('payment_requests').insert({
        'user_id': userId,
        'email': email,
        'image_url': imageUrl,
        'status': 'pending',
      });
    } catch (e) {
      print('SEND RECEIPT ERROR: $e');
      rethrow;
    }
  }
}
