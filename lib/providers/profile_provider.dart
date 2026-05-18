import 'package:flutter/material.dart';
import 'package:skill_swap_project/models/user_model.dart';

class ProfileProvider with ChangeNotifier {
  UserModel? _profileData;

  UserModel? get profileData => _profileData;

  void loadUserProfile() {
    _profileData = UserModel(
      id: 'usr_99',
      name: 'Sabbir Rahman',
      email: 'sabbir@university.edu',
      location: 'Uttara, Dhaka',
      bio:
          'Yoga instructor with 8 years of experience. I love sharing mindfulness practices with my community.',
      tokens: 42.0,
      successfulSwaps: 12,
      teachesSkill: 'Bengali',
      learnsSkill: 'Python',
    );
    notifyListeners();
  }

  void setProfile(UserModel profile) {
    _profileData = profile;
    notifyListeners();
  }

  void clearProfile() {
    _profileData = null;
    notifyListeners();
  }

  void updateTokens(double amount) {
    if (_profileData != null) {
      _profileData = UserModel(
        id: _profileData!.id,
        name: _profileData!.name,
        email: _profileData!.email,
        location: _profileData!.location,
        bio: _profileData!.bio,
        tokens: _profileData!.tokens + amount,
        successfulSwaps: _profileData!.successfulSwaps,
        teachesSkill: _profileData!.teachesSkill,
        learnsSkill: _profileData!.learnsSkill,
      );
      notifyListeners();
    }
  }

  void incrementSuccessfulSwaps() {
    if (_profileData != null) {
      _profileData = UserModel(
        id: _profileData!.id,
        name: _profileData!.name,
        email: _profileData!.email,
        location: _profileData!.location,
        bio: _profileData!.bio,
        tokens: _profileData!.tokens,
        successfulSwaps: _profileData!.successfulSwaps + 1,
        teachesSkill: _profileData!.teachesSkill,
        learnsSkill: _profileData!.learnsSkill,
      );
      notifyListeners();
    }
  }

  void updateProfile({
    String? name,
    String? location,
    String? bio,
    String? teachesSkill,
    String? learnsSkill,
  }) {
    if (_profileData != null) {
      _profileData = UserModel(
        id: _profileData!.id,
        name: name ?? _profileData!.name,
        email: _profileData!.email,
        location: location ?? _profileData!.location,
        bio: bio ?? _profileData!.bio,
        tokens: _profileData!.tokens,
        successfulSwaps: _profileData!.successfulSwaps,
        teachesSkill: teachesSkill ?? _profileData!.teachesSkill,
        learnsSkill: learnsSkill ?? _profileData!.learnsSkill,
      );
      notifyListeners();
    }
  }
}
