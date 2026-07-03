import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoverProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Map<String, dynamic>> _allSkills = [];
  List<Map<String, dynamic>> _filteredSkills = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<String> categories = [
    'All',
    'Development',
    'Design',
    'Marketing',
    'Language',
    'Music',
    'Cooking',
    'Fitness',
    'Photography',
    'Writing',
    'Business',
    'Technology',
  ];

  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get skills => _filteredSkills;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> fetchDiscoverSkills() async {
    _isLoading = true;
    notifyListeners();
    try {
      try {
        final response = await _supabase
            .from('skills')
            .select('id, title, skill_name, category, description, location, post_type, created_at, user_id, users!user_id(id, name, avatar_url)')
            .order('created_at', ascending: false);
        _allSkills = List<Map<String, dynamic>>.from(response);
      } catch (e) {
        debugPrint("Error fetching skills with created_at order: $e");
        final response = await _supabase
            .from('skills')
            .select('id, title, skill_name, category, description, location, post_type, created_at, user_id, users!user_id(id, name, avatar_url)');
        _allSkills = List<Map<String, dynamic>>.from(response);
      }
      _filterByCategory(_selectedCategory);
    } catch (e) {
      debugPrint("Error: $e");
      _allSkills = [];
      _filterByCategory(_selectedCategory);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _filterByCategory(category);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    _filterByCategory(_selectedCategory);
    notifyListeners();
  }

  void _filterByCategory(String category) {
    final query = _searchQuery.toLowerCase();

    if (category == 'All') {
      _filteredSkills = _allSkills.where((s) {
        final skillName = (s['skill_name'] ?? s['title'] ?? '')
            .toString()
            .toLowerCase();
        final userName = (s['users']?['name'] ?? '').toString().toLowerCase();
        return query.isEmpty ||
            skillName.contains(query) ||
            userName.contains(query);
      }).toList();
    } else {
      _filteredSkills = _allSkills.where((s) {
        final skillCategory = s['category']?.toString() ?? 'General';
        final matchesCategory = skillCategory == category;
        final skillName = (s['skill_name'] ?? s['title'] ?? '')
            .toString()
            .toLowerCase();
        final userName = (s['users']?['name'] ?? '').toString().toLowerCase();
        final matchesQuery =
            query.isEmpty ||
            skillName.contains(query) ||
            userName.contains(query);
        return matchesCategory && matchesQuery;
      }).toList();
    }
  }

  Future<bool> createSkillPost({
    required String skillName,
    required String category,
    required String description,
    required String postType,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || skillName.trim().isEmpty) return false;

    try {
      final userData = await _supabase
          .from('users')
          .select('location')
          .eq('id', userId)
          .maybeSingle();

      final Map<String, dynamic> postData = {
        'user_id': userId,
        'title': skillName.trim(),
        'skill_name': skillName.trim(),
        'category': category.isNotEmpty ? category : 'General',
        'description': description.trim(),
        'location': userData?['location'] ?? 'Dhaka',
        'post_type': postType.isNotEmpty ? postType : 'Swap',
        'created_at': DateTime.now().toIso8601String(),
      };

      try {
        await _supabase.from('skills').insert(postData);
      } catch (e) {
        debugPrint('Create skill post initial error: $e');
        final message = e.toString().toLowerCase();
        final fallback = Map<String, dynamic>.from(postData);

        if (message.contains('post_type')) {
          fallback.remove('post_type');
        }
        if (message.contains('category')) {
          fallback.remove('category');
        }
        if (message.contains('created_at')) {
          fallback.remove('created_at');
        }
        if (message.contains('location')) {
          fallback.remove('location');
        }
        if (message.contains('skill_name')) {
          fallback.remove('skill_name');
          fallback['title'] = skillName.trim();
        }
        if (message.contains('title') && !fallback.containsKey('title')) {
          fallback['title'] = skillName.trim();
        }

        try {
          await _supabase.from('skills').insert(fallback);
        } catch (e2) {
          debugPrint('Create skill post fallback failed: $e2');
          return false;
        }
      }

      await fetchDiscoverSkills();
      return true;
    } catch (e) {
      debugPrint('Create skill post error: $e');
      return false;
    }
  }

  Future<bool> sendSwapRequestFromDiscover(
    String receiverId,
    String skillId, {
    required String senderId,
  }) async {
    try {
      final payload = {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'status': 'Pending',
        'request_type': 'Swap',
        'created_at': DateTime.now().toIso8601String(),
      };

      if (skillId.isNotEmpty) {
        payload['skill_id'] = skillId;
      }

      await _supabase.from('swaps').insert(payload);
      return true;
    } catch (e) {
      debugPrint('sendSwapRequestFromDiscover error: $e');
      return false;
    }
  }

  Future<bool> sendHelpRequestFromDiscover(
    String receiverId,
    String skillName, {
    required String senderId,
  }) async {
    try {
      await _supabase.from('swaps').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'skill_name': skillName,
        'status': 'Pending',
        'request_type': 'Help',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('sendHelpRequestFromDiscover error: $e');
      return false;
    }
  }

  Future<bool> sendRequest(
    String receiverId,
    String skillName,
    String type,
  ) async {
    try {
      await _supabase.from('swaps').insert({
        'sender_id': _supabase.auth.currentUser?.id,
        'receiver_id': receiverId,
        'skill_name': skillName,
        'status': 'Pending',
        'request_type': type,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint('sendRequest error: $e');
      return false;
    }
  }
}
