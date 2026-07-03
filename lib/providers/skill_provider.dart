import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/skill_model.dart';

class SkillProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<SkillModel> _skills = [];
  List<SkillModel> _createdSkills = [];
  bool _isLoading = false;

  List<SkillModel> get skills => _skills;
  List<SkillModel> get createdSkills => _createdSkills;
  bool get isLoading => _isLoading;

  SkillProvider() {
    fetchSkills();
  }

  Future<void> fetchSkills() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _supabase.from('skills').select('*');

      debugPrint("📊 RAW DATABASE RESPONSE: $response");
      debugPrint("📊 RESPONSE TYPE: ${response.runtimeType}");
      debugPrint("📊 TOTAL ITEMS FETCHED: ${(response as List).length}");

      _skills = (response as List)
          .map((json) => SkillModel.fromJson(json))
          .toList();

      debugPrint(
        "✅ PARSING SUCCESSFUL! TOTAL SKILLS IN LIST: ${_skills.length}",
      );
    } catch (e, stacktrace) {
      debugPrint("❌ ERROR FETCHING SKILLS: $e");
      debugPrint("❌ STACKTRACE: $stacktrace");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSkill({
    required String title,
    required String description,
    required String category,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase.from('skills').insert({
        'title': title,
        'description': description,
        'category': category,
        'created_by': user.id,
        'created_at': DateTime.now().toIso8601String(),
      });
      await fetchSkills();
      await fetchCreatedSkills();
    } catch (e) {
      debugPrint("Error adding skill: $e");
    }
  }

  Future<void> fetchCreatedSkills() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();
    try {
      final response = await _supabase
          .from('skills')
          .select('*')
          .eq('created_by', user.id)
          .order('created_at', ascending: false);

      _createdSkills = (response as List)
          .map((json) => SkillModel.fromJson(json))
          .toList();

      debugPrint("✅ CREATED SKILLS FETCHED! TOTAL: ${_createdSkills.length}");
    } catch (e, stacktrace) {
      debugPrint("❌ ERROR FETCHING CREATED SKILLS: $e");
      debugPrint("❌ STACKTRACE: $stacktrace");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
