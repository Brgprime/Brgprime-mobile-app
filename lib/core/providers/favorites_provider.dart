import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider with ChangeNotifier {
  static const String _storageKey = 'saved_property_ids';
  Set<String> _savedIds = {};
  bool _isLoading = true;

  FavoritesProvider() {
    _loadFavorites();
  }

  Set<String> get savedIds => _savedIds;
  bool get isLoading => _isLoading;

  bool isFavorite(String propertyId) {
    return _savedIds.contains(propertyId);
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList(_storageKey) ?? [];
      _savedIds = savedList.toSet();
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String propertyId) async {
    if (_savedIds.contains(propertyId)) {
      _savedIds.remove(propertyId);
    } else {
      _savedIds.add(propertyId);
    }
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_storageKey, _savedIds.toList());
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  Future<void> removeFavorite(String propertyId) async {
    if (_savedIds.contains(propertyId)) {
      _savedIds.remove(propertyId);
      notifyListeners();
      
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_storageKey, _savedIds.toList());
      } catch (e) {
        debugPrint('Error removing favorite: $e');
      }
    }
  }
}
