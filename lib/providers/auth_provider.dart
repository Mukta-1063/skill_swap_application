import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    setLoading(false);
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 2));
    setLoading(false);
    return true;
  }
}
