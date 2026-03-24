import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class UserProvider extends ChangeNotifier {
  UserRole _currentUserRole = UserRole.renter;
  bool _isLoading = true;
  
  // Profile data
  String _name = 'John Doe';
  String _email = 'johndoe@brgprime.ng';
  String _phone = '+234 812 345 6789';
  String _bio = 'Real Estate enthusiast helping clients find their perfect investment.';
  String? _profileImageUrl;

  UserRole get currentUserRole => _currentUserRole;
  bool get isLoading => _isLoading;
  
  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get bio => _bio;
  String? get profileImageUrl => _profileImageUrl;

  bool get isAgent => _currentUserRole == UserRole.agent;
  bool get isRenter => _currentUserRole == UserRole.renter;
  bool get isBuyer => _currentUserRole == UserRole.buyer;

  bool _isRoleExplicitlySet = false;

  UserProvider() {
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load Role
    if (!_isRoleExplicitlySet) {
      final roleValue = prefs.getInt('user_role_value');
      if (roleValue != null) {
        _currentUserRole = UserRole.fromValue(roleValue);
      }
    }
    
    // Load Profile Info
    _name = prefs.getString('user_name') ?? _name;
    _email = prefs.getString('user_email') ?? _email;
    _phone = prefs.getString('user_phone') ?? _phone;
    _bio = prefs.getString('user_bio') ?? _bio;
    _profileImageUrl = prefs.getString('user_profile_image');

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String bio,
    String? imageUrl,
  }) async {
    _name = name;
    _phone = phone;
    _bio = bio;
    if (imageUrl != null) _profileImageUrl = imageUrl;
    
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_phone', phone);
    await prefs.setString('user_bio', bio);
    if (imageUrl != null) await prefs.setString('user_profile_image', imageUrl);
  }

  Future<void> setUserRole(UserRole role) async {
    _currentUserRole = role;
    _isRoleExplicitlySet = true;
    _isLoading = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_role_value', role.value);
  }

  void toggleRole() {
    switch (_currentUserRole) {
      case UserRole.agent:
        setUserRole(UserRole.renter);
        break;
      case UserRole.renter:
        setUserRole(UserRole.buyer);
        break;
      case UserRole.buyer:
        setUserRole(UserRole.agent);
        break;
      default:
        setUserRole(UserRole.agent);
    }
  }
}
