import 'package:flutter/material.dart';
import 'package:skill_swap_project/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  UserModel? _currentUser;
  final Map<String, String> _credentials = {};
  final Map<String, UserModel> _accounts = {};

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;
  String? get username => _currentUser?.name;
  String? get email => _currentUser?.email;

  AuthProvider() {
    _addDefaultAccount();
  }

  void _addDefaultAccount() {
    final defaultUser = UserModel(
      id: 'usr_99',
      name: 'Sabbir Rahman',
      email: 'demo@skillswap.com',
      location: 'Uttara, Dhaka',
      bio:
          'Yoga instructor with 8 years of experience. I love sharing mindfulness practices with my community.',
      tokens: 42.0,
      successfulSwaps: 12,
      teachesSkill: 'Bengali',
      learnsSkill: 'Python',
    );
    _accounts[defaultUser.email] = defaultUser;
    _credentials[defaultUser.email] = 'password123';
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));

    final isValid = _credentials[email] == password;
    if (isValid) {
      _currentUser = _accounts[email];
    } else {
      _currentUser = null;
    }

    setLoading(false);
    return isValid;
  }

  Future<bool> register(
    String name,
    String email,
    String password, {
    String location = 'Northbridge',
    String teaches = 'Bengali',
    String learns = 'Python',
  }) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return false;
    }

    if (_accounts.containsKey(email)) {
      return false;
    }

    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));

    final newUser = UserModel(
      id: 'usr_${_accounts.length + 1}',
      name: name,
      email: email,
      location: location,
      bio: '',
      tokens: 10.0,
      successfulSwaps: 0,
      teachesSkill: teaches,
      learnsSkill: learns,
    );

    _accounts[email] = newUser;
    _credentials[email] = password;
    _currentUser = newUser;

    setLoading(false);
    return true;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
