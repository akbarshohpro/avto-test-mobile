import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final adminRepositoryProvider = Provider((ref) => AdminRepository());

class AdminRepository {
  final _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getUsers({String? searchQuery}) async {
    var query = _supabase.from('profiles').select();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('email', '%$searchQuery%');
    }

    return await query.order('created_at', ascending: false);
  }

  Future<List<Map<String, dynamic>>> getPaymentRequests() async {
    return await _supabase
        .from('payment_requests')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);
  }

  Future<void> updatePaymentRequestStatus({
    required String requestId,
    required String userId,
    required String status,
  }) async {
    // 1. Update the request status
    await _supabase
        .from('payment_requests')
        .update({'status': status})
        .eq('id', requestId);

    // 2. If approved, automatically grant Pro status to the user
    if (status == 'approved') {
      await _supabase
          .from('profiles')
          .update({'is_pro': true})
          .eq('id', userId);
    }
  }

  Future<void> setProStatus(String userId, bool isPro) async {
    await _supabase
        .from('profiles')
        .update({'is_pro': isPro})
        .eq('id', userId);
  }
}
