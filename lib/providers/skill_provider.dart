import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SkillProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _allSkills = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get allSkills => _allSkills;
  bool get isLoading => _isLoading;

  SkillProvider() {
    fetchSkills();
  }

  Future<void> fetchSkills() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _supabase.from('skills').select('*');
      _allSkills = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
