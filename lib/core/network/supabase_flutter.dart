import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';
import '../../models/skill_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<UserModel?> getCurrentUser(String userId) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<SkillModel>> fetchDiscoverSkills() async {
    try {
      final response = await _client
          .from('skills')
          .select('*, users:user_id(*)')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => SkillModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchSwapRequests(String userId) async {
    try {
      final response = await _client
          .from('swaps')
          .select('*, sender:sender_id(*), receiver:receiver_id(*)')
          .or('sender_id.eq.$userId,receiver_id.eq.$userId');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<bool> sendSwapRequest({
    required String senderId,
    required String receiverId,
    required String skillId,
    required String status,
  }) async {
    try {
      await _client.from('swaps').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'skill_id': skillId,
        'status': status,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sendHelpRequest({
    required String senderId,
    required String receiverId,
    required String skillName,
    required String status,
  }) async {
    try {
      await _client.from('swaps').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'skill_name': skillName,
        'status': status,
        'request_type': 'Help',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }
}
