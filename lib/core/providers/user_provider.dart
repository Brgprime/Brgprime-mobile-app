import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../services/api_client.dart';
import '../../routes/app_router.dart';

/// Single-user store, backed by the BRG Prime API.
/// Keeps the same getters older screens rely on; the legacy role getters
/// remain as harmless shims.
class UserProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  String _id = '';
  String _name = '';
  String _email = '';
  String _phone = '';
  String _bio = '';
  String _profileImageUrl = 'https://i.pravatar.cc/150?u=brgprime';
  String _role = 'user';
  String? _token;
  DateTime? _joinDate;
  Map<String, dynamic>? _subscription;
  bool _isLoading = true;

  UserProvider() {
    _load();
  }

  String get id => _id;
  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get bio => _bio;
  String get profileImageUrl => _profileImageUrl;
  String get role => _role;
  bool get isAdmin => _role == 'admin';
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null;
  DateTime get joinDate => _joinDate ?? DateTime.now();
  Map<String, dynamic>? get subscription => _subscription;

  String get firstName => _name.trim().isEmpty ? '' : _name.trim().split(' ').first;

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
    _name = prefs.getString('user_name') ?? '';
    _email = prefs.getString('user_email') ?? '';
    _phone = prefs.getString('user_phone') ?? '';
    _bio = prefs.getString('user_bio') ?? '';
    _profileImageUrl = prefs.getString('user_avatar') ?? _profileImageUrl;
    _role = prefs.getString('user_role') ?? 'user';
    _id = prefs.getString('user_id') ?? '';
    _token = _api.token;
    final jd = prefs.getString('user_joinDate');
    _joinDate = jd != null ? DateTime.tryParse(jd) : null;
    _isLoading = false;
    AppRouter.isAuthenticated = _token != null;
    AppRouter.isAdmin = _role == 'admin';
    notifyListeners();
    if (_token != null) fetchMe();
  }

  // ── Auth ──────────────────────────────────────────────────────────
  Future<void> login({required String email, required String password}) async {
    final res = await _api.post('/auth/login', body: {'email': email, 'password': password});
    await _setSession(res.data);
  }

  /// Returns the raw data map ({ requiresVerification, devOtp? }).
  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final res = await _api.post('/auth/register', body: {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> verifyOtp({required String email, required String code}) async {
    final res = await _api.post('/auth/verify-otp', body: {'email': email, 'code': code});
    await _setSession(res.data);
  }

  Future<Map<String, dynamic>> resendOtp(String email) async {
    final res = await _api.post('/auth/resend-otp', body: {'email': email});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> fetchMe() async {
    try {
      final res = await _api.get('/auth/me');
      _apply((res.data as Map)['user'] as Map<String, dynamic>);
      await _persist();
      notifyListeners();
    } on ApiException catch (e) {
      if (e.status == 401) await logout();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? bio,
    String? imageUrl,
  }) async {
    final res = await _api.patch('/users/me', body: {
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (bio != null) 'bio': bio,
      if (imageUrl != null) 'profileImageUrl': imageUrl,
    });
    _apply((res.data as Map)['user'] as Map<String, dynamic>);
    await _persist();
    notifyListeners();
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _api.post('/users/me/change-password',
        body: {'currentPassword': currentPassword, 'newPassword': newPassword});
  }

  Future<void> logout() async {
    _token = null;
    _subscription = null;
    await _api.setToken(null);
    await _api.setRefreshToken(null);
    AppRouter.isAuthenticated = false;
    AppRouter.isAdmin = false;
    final prefs = await SharedPreferences.getInstance();
    for (final k in [
      'user_id', 'user_name', 'user_email', 'user_phone',
      'user_bio', 'user_avatar', 'user_role', 'user_subscription',
    ]) {
      await prefs.remove(k);
    }
    notifyListeners();
  }

  // ── Internals ─────────────────────────────────────────────────────
  Future<void> _setSession(dynamic data) async {
    final map = data as Map;
    _token = map['token'] as String?;
    await _api.setToken(_token);
    await _api.setRefreshToken(map['refreshToken'] as String?);
    AppRouter.isAuthenticated = _token != null;
    _apply(map['user'] as Map<String, dynamic>);
    await _persist();
    notifyListeners();
  }

  void _apply(Map<String, dynamic> user) {
    _id = user['id'] as String? ?? _id;
    _name = user['name'] as String? ?? _name;
    _email = user['email'] as String? ?? _email;
    _phone = user['phone'] as String? ?? _phone;
    _bio = user['bio'] as String? ?? _bio;
    _profileImageUrl =
        (user['profileImageUrl'] ?? user['avatarUrl'] ?? _profileImageUrl) as String;
    _role = user['role'] as String? ?? _role;
    AppRouter.isAdmin = _role == 'admin';
    final jd = user['joinDate'];
    if (jd is String) _joinDate = DateTime.tryParse(jd) ?? _joinDate;
    if (user['subscription'] is Map) {
      _subscription = Map<String, dynamic>.from(user['subscription'] as Map);
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', _id);
    await prefs.setString('user_name', _name);
    await prefs.setString('user_email', _email);
    await prefs.setString('user_phone', _phone);
    await prefs.setString('user_bio', _bio);
    await prefs.setString('user_avatar', _profileImageUrl);
    await prefs.setString('user_role', _role);
    await prefs.setString(
        'user_joinDate', (_joinDate ?? DateTime.now()).toIso8601String());
  }
}
