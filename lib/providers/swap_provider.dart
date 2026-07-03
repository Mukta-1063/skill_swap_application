import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SwapProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Map<String, dynamic>> _acceptedSwaps = [];
  List<Map<String, dynamic>> _pendingSwaps = [];
  List<Map<String, dynamic>> _rejectedSwaps = [];
  List<Map<String, dynamic>> _completedSwaps = [];

  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get acceptedSwaps => _acceptedSwaps;
  List<Map<String, dynamic>> get pendingSwaps => _pendingSwaps;
  List<Map<String, dynamic>> get rejectedSwaps => _rejectedSwaps;
  List<Map<String, dynamic>> get completedSwaps => _completedSwaps;

  Future<void> fetchSwaps() async {
    _isLoading = true;
    notifyListeners();

    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final response = await _supabase
          .from('swaps')
          .select(
            'id,sender_id,receiver_id,skill_name,status,request_type,token_value,created_at',
          )
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false);

      final allSwaps = List<Map<String, dynamic>>.from(response);
      final userIds = allSwaps
          .expand((swap) => [swap['sender_id'], swap['receiver_id']])
          .whereType<String>()
          .toSet()
          .toList();

      final userMap = <String, Map<String, dynamic>>{};
      if (userIds.isNotEmpty) {
        final userResponse = await _supabase
            .from('users')
            .select('id,name,email,location')
            .filter('id', 'in', userIds);

        for (final user in List<Map<String, dynamic>>.from(userResponse)) {
          userMap[user['id'].toString()] = user;
        }
      }

      final enrichedSwaps = allSwaps.map((swap) {
        final senderId = swap['sender_id']?.toString();
        final receiverId = swap['receiver_id']?.toString();

        return {
          ...swap,
          'sender': senderId != null
              ? userMap[senderId] ?? {'name': 'Unknown'}
              : null,
          'receiver': receiverId != null
              ? userMap[receiverId] ?? {'name': 'Unknown'}
              : null,
        };
      }).toList();

      _pendingSwaps = enrichedSwaps
          .where((swap) => swap['status'] == 'Pending')
          .toList();
      _acceptedSwaps = enrichedSwaps
          .where((swap) => swap['status'] == 'Accepted')
          .toList();
      _rejectedSwaps = enrichedSwaps
          .where((swap) => swap['status'] == 'Rejected')
          .toList();
      _completedSwaps = enrichedSwaps
          .where((swap) => swap['status'] == 'Completed')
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
        'request_type': 'Swap',
        'token_value': 0,
        'created_at': DateTime.now().toIso8601String(),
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
