import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SwapProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Map<String, dynamic>> _acceptedSwaps = [];
  List<Map<String, dynamic>> _pendingSwaps = [];
  List<Map<String, dynamic>> _rejectedSwaps = [];

  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get acceptedSwaps => _acceptedSwaps;
  List<Map<String, dynamic>> get pendingSwaps => _pendingSwaps;
  List<Map<String, dynamic>> get rejectedSwaps => _rejectedSwaps;

  Future<void> fetchSwaps() async {
    _isLoading = true;
    notifyListeners();

    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final response = await _supabase
          .from('swaps')
          .select('*, sender:users!sender_id(*), receiver:users!receiver_id(*)')
          .or('sender_id.eq.$userId,receiver_id.eq.$userId');

      final allSwaps = List<Map<String, dynamic>>.from(response);

      _pendingSwaps = allSwaps
          .where((swap) => swap['status'] == 'Pending')
          .toList();
      _acceptedSwaps = allSwaps
          .where((swap) => swap['status'] == 'Accepted')
          .toList();
      _rejectedSwaps = allSwaps
          .where((swap) => swap['status'] == 'Rejected')
          .toList();
    } catch (e) {
      debugPrint("Error fetching swaps: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendSwapRequest(String receiverId, String skill) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await _supabase.from('swaps').insert({
        'sender_id': userId,
        'receiver_id': receiverId,
        'skill_name': skill,
        'status': 'Pending',
      });
      await fetchSwaps();
    } catch (e) {
      debugPrint("Error sending swap request: $e");
    }
  }

  Future<void> updateSwapStatus(String swapId, String status) async {
    try {
      await _supabase.from('swaps').update({'status': status}).eq('id', swapId);
      await fetchSwaps();
    } catch (e) {
      debugPrint("Error updating swap status: $e");
    }
  }
}
