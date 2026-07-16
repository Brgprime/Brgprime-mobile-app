import 'package:flutter/material.dart';
import '../services/api_client.dart';

class FavoritesProvider with ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  Set<String> _savedIds = {};
  bool _isLoading = true;

  Set<String> get savedIds => _savedIds;
  bool get isLoading => _isLoading;

  bool isFavorite(String propertyId) => _savedIds.contains(propertyId);

  Future<void> fetch() async {
    try {
      final res = await _api.get('/favorites/ids');
      final ids = ((res.data as Map)['ids'] as List).cast<String>();
      _savedIds = ids.toSet();
    } on ApiException {
      // Not logged in yet — leave empty.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Optimistic toggle; reconciles with the server response.
  Future<void> toggleFavorite(String propertyId) async {
    final was = _savedIds.contains(propertyId);
    if (was) {
      _savedIds.remove(propertyId);
    } else {
      _savedIds.add(propertyId);
    }
    notifyListeners();
    try {
      final res = await _api.post('/favorites/$propertyId/toggle');
      final saved = (res.data as Map)['saved'] == true;
      if (saved) {
        _savedIds.add(propertyId);
      } else {
        _savedIds.remove(propertyId);
      }
      notifyListeners();
    } on ApiException {
      // Revert on failure.
      if (was) {
        _savedIds.add(propertyId);
      } else {
        _savedIds.remove(propertyId);
      }
      notifyListeners();
    }
  }

  Future<void> removeFavorite(String propertyId) async {
    if (_savedIds.contains(propertyId)) {
      await toggleFavorite(propertyId);
    }
  }
}
