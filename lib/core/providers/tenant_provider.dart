import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tenant.dart';

class TenantProvider with ChangeNotifier {
  static const String _storageKey = 'user_tenants';
  List<Tenant> _tenants = [];
  bool _isLoading = true;

  TenantProvider() {
    _loadTenants();
  }

  List<Tenant> get tenants => _tenants;
  bool get isLoading => _isLoading;

  Future<void> _loadTenants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tenantsJson = prefs.getStringList(_storageKey) ?? [];
      _tenants = tenantsJson
          .map((item) => Tenant.fromJson(jsonDecode(item)))
          .toList();
    } catch (e) {
      debugPrint('Error loading tenants: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTenant(Tenant tenant) async {
    _tenants.insert(0, tenant);
    notifyListeners();
    
    await _saveTenants();
  }

  Future<void> removeTenant(String id) async {
    _tenants.removeWhere((t) => t.id == id);
    notifyListeners();
    
    await _saveTenants();
  }

  Future<void> _saveTenants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tenantsJson = _tenants
          .map((item) => jsonEncode(item.toJson()))
          .toList();
      await prefs.setStringList(_storageKey, tenantsJson);
    } catch (e) {
      debugPrint('Error saving tenants: $e');
    }
  }

  List<Tenant> getTenantsForProperty(String propertyId) {
    return _tenants.where((t) => t.propertyId == propertyId).toList();
  }
}
