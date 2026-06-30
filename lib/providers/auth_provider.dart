import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  UserModel? _currentUser;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;
  String? get username => _currentUser?.name;
  String? get email => _currentUser?.email;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String> _getCurrentLocationName() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'Dhaka';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return 'Dhaka';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        return placemarks.first.subAdministrativeArea ??
            placemarks.first.locality ??
            'Dhaka';
      }
      return 'Dhaka';
    } catch (e) {
      debugPrint("Location Fetch Error: $e");
      return 'Dhaka';
    }
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);

    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final String? userId = response.user?.id;

      if (userId != null) {
        String currentDistrict = await _getCurrentLocationName();

        try {
          await _supabase
              .from('users')
              .update({'location': currentDistrict})
              .eq('id', userId);
        } catch (e) {
          debugPrint("Failed to update dynamic location in DB: $e");
        }

        try {
          final userData = await _supabase
              .from('users')
              .select()
              .eq('id', userId)
              .single();

          _currentUser = UserModel.fromJson(userData);
        } catch (dbError) {
          debugPrint("Database Fetch Warning: $dbError");
          _currentUser = UserModel(
            id: userId,
            name: response.user?.userMetadata?['full_name'] ?? 'User',
            email: response.user?.email ?? email.trim(),
            location: currentDistrict,
            bio: '',
            successfulSwaps: 0,
            teachesSkill: response.user?.userMetadata?['teaches_skill'] ?? '',
            learnsSkill: response.user?.userMetadata?['learns_skill'] ?? '',
            tokens: 0.0,
          );
        }

        setLoading(false);
        return true;
      }

      setLoading(false);
      return false;
    } catch (e) {
      debugPrint("Login Error: $e");
      _currentUser = null;
      setLoading(false);
      rethrow;
    }
  }

  Future<bool> register(
    String name,
    String email,
    String password,
    String phone,
    String teaches,
    String learns,
  ) async {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        password.trim().isEmpty ||
        phone.trim().isEmpty ||
        teaches.trim().isEmpty ||
        learns.trim().isEmpty) {
      throw 'Please fill in all fields.';
    }

    setLoading(true);

    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
        data: {
          'full_name': name.trim(),
          'phone': phone.trim(),
          'teaches_skill': teaches.trim(),
          'learns_skill': learns.trim(),
        },
      );

      final String? userId = response.user?.id;

      if (userId != null) {
        String currentDistrict = await _getCurrentLocationName();

        final Map<String, dynamic> userPayload = {
          'id': userId,
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'location': currentDistrict,
          'bio': '',
          'wallet_balance': 100.0,
          'monthly_token_limit': 100,
          'monthly_tokens_used': 0,
          'successful_swaps': 0,
          'teaches_skill': teaches.trim(),
          'learns_skill': learns.trim(),
        };

        try {
          await _supabase.from('users').insert(userPayload);
        } catch (dbError) {
          debugPrint("Database Insert Warning: $dbError");
        }

        _currentUser = UserModel.fromJson(userPayload);
        setLoading(false);
        return true;
      }

      setLoading(false);
      return false;
    } catch (e) {
      debugPrint("Registration Error: $e");
      setLoading(false);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint("Logout Error: $e");
    } finally {
      _currentUser = null;
      notifyListeners();
    }
  }
}
