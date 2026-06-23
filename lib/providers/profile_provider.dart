import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class ProfileProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  UserModel? _profileData;
  bool _isLoading = false;

  UserModel? get profileData => _profileData;
  bool get isLoading => _isLoading;

  Future<void> loadUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      _profileData = UserModel.fromJson(response);
    } catch (e) {
      debugPrint("Error loading user profile: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setProfile(UserModel profile) {
    _profileData = profile;
    notifyListeners();
  }

  void clearProfile() {
    _profileData = null;
    notifyListeners();
  }

  Future<void> updateTokens(double amount) async {
    final user = _supabase.auth.currentUser;
    if (user == null || _profileData == null) return;

    try {
      final newTokens = _profileData!.tokens + amount;

      await _supabase
          .from('users')
          .update({'wallet_balance': newTokens})
          .eq('id', user.id);

      await loadUserProfile();
    } catch (e) {
      debugPrint("Error updating tokens: $e");
    }
  }

  Future<void> incrementSuccessfulSwaps() async {
    final user = _supabase.auth.currentUser;
    if (user == null || _profileData == null) return;

    try {
      final newSwaps = _profileData!.successfulSwaps + 1;

      await _supabase
          .from('users')
          .update({'successful_swaps': newSwaps})
          .eq('id', user.id);

      await loadUserProfile();
    } catch (e) {
      debugPrint("Error incrementing swaps: $e");
    }
  }

  Future<void> updateProfile({
    String? name,
    String? location,
    String? bio,
    String? teachesSkill,
    String? learnsSkill,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null || _profileData == null) return;

    try {
      final Map<String, dynamic> updates = {
        if (name != null) 'name': name,
        if (location != null) 'location': location,
        if (bio != null) 'bio': bio,
        if (teachesSkill != null) 'teaches_skill': teachesSkill,
        if (learnsSkill != null) 'learns_skill': learnsSkill,
      };

      if (updates.isNotEmpty) {
        await _supabase.from('users').update(updates).eq('id', user.id);

        await loadUserProfile();
      }
    } catch (e) {
      debugPrint("Error updating profile: $e");
    }
  }
}
