import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../../routes/app_router.dart';

/// Single-user store ported from the web `stores/user.js`.
/// There is no role system — everyone can browse AND list. The legacy
/// role getters are retained as harmless shims so older screens compile.
class UserProvider extends ChangeNotifier {
  String _name = 'Tunde Adeyemi';
  String _email = 'tunde@example.com';
  String _phone = '08012345678';
  String _bio = 'Real estate enthusiast based in Lagos.';
  String _profileImageUrl = 'https://i.pravatar.cc/150?u=brgprime';
  String? _token;
  DateTime? _joinDate;
  bool _isLoading = true;

  UserProvider() {
    _load();
  }

  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get bio => _bio;
  String get profileImageUrl => _profileImageUrl;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null;
  DateTime get joinDate => _joinDate ?? DateTime.now();

  String get firstName => _name.trim().split(' ').first;

  /// Up to two uppercase initials from the name.
  String get initials {
    final parts = _name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  }

  // ── Legacy role shims (no role system in the new design) ─────────
  UserRole get currentUserRole => UserRole.user;
  bool get isAgent => false;
  bool get isRenter => false;
  bool get isBuyer => false;
  Future<void> setUserRole(UserRole role) async {}
  void toggleRole() {}

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString('user_name') ?? _name;
    _email = prefs.getString('user_email') ?? _email;
    _phone = prefs.getString('user_phone') ?? _phone;
    _bio = prefs.getString('user_bio') ?? _bio;
    _profileImageUrl = prefs.getString('user_avatar') ?? _profileImageUrl;
    _token = prefs.getString('user_token');
    final jd = prefs.getString('user_joinDate');
    _joinDate = jd != null ? DateTime.tryParse(jd) : null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> login({
    String? name,
    String? email,
    String? phone,
    String? token,
  }) async {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (phone != null) _phone = phone;
    _token = token ?? 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    _joinDate ??= DateTime.now();
    AppRouter.isAuthenticated = true;
    await _persist();
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    AppRouter.isAuthenticated = false;
    final prefs = await SharedPreferences.getInstance();
    for (final k in ['user_token', 'user_name', 'user_email', 'user_phone', 'user_bio', 'user_avatar']) {
      await prefs.remove(k);
    }
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? bio,
    String? imageUrl,
  }) async {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (phone != null) _phone = phone;
    if (bio != null) _bio = bio;
    if (imageUrl != null) _profileImageUrl = imageUrl;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _name);
    await prefs.setString('user_email', _email);
    await prefs.setString('user_phone', _phone);
    await prefs.setString('user_bio', _bio);
    await prefs.setString('user_avatar', _profileImageUrl);
    if (_token != null) await prefs.setString('user_token', _token!);
    await prefs.setString('user_joinDate', (_joinDate ?? DateTime.now()).toIso8601String());
  }
}
