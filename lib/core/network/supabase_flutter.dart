import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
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
      final response = await _client.from('discover').select();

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
          .select(
            'id,sender_id,receiver_id,skill_name,status,request_type,created_at',
          )
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('fetchSwapRequests error: $e');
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
      });
      return true;
    } catch (e) {
      debugPrint('Supabase sendSwapRequest error: $e');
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
      });
      return true;
    } catch (e) {
      debugPrint('Supabase sendHelpRequest error: $e');
      return false;
    }
  }

  Future<bool> uploadAndAddCredential({
    required String title,
    required dynamic file,
    required String filePath,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return false;

      await _client.storage.from('credentials').upload(filePath, file);

      final String fileUrl = _client.storage
          .from('credentials')
          .getPublicUrl(filePath);

      await _client.from('credentials').insert({
        'user_id': user.id,
        'title': title,
        'file_url': fileUrl,
      });

      return true;
    } catch (e) {
      return false;
    }
  }
}
