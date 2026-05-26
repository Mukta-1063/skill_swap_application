import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoverProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Map<String, dynamic>> _skills = [];

  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get skills => _skills;

  Future<void> fetchDiscoverSkills() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('skills')
          .select('*, users:user_id(*)');

      _skills = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("Error fetching discover skills: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendSwapRequestFromDiscover(
    String receiverId,
    String skillName, {
    String? senderId,
  }) async {
    final userId = senderId ?? _supabase.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      await _supabase.from('swaps').insert({
        'sender_id': userId,
        'receiver_id': receiverId,
        'skill_name': skillName,
        'status': 'Pending',
        'request_type': 'Swap',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint("Error sending swap request: $e");
      return false;
    }
  }

  Future<bool> sendHelpRequestFromDiscover(
    String receiverId,
    String skillName, {
    String? senderId,
  }) async {
    final userId = senderId ?? _supabase.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      await _supabase.from('swaps').insert({
        'sender_id': userId,
        'receiver_id': receiverId,
        'skill_name': skillName,
        'status': 'Pending',
        'request_type': 'Help',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint("Error sending help request: $e");
      return false;
    }
  }
}
