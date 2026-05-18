import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _username;

  bool get isLoading => _isLoading;
  String? get username => _username;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _username = email.isNotEmpty ? email : null;
    setLoading(false);
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    _username = email.isNotEmpty ? email : null;
    setLoading(false);
    return true;
  }
}
