import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/property.dart';
import '../constants/app_constants.dart';

class PropertyProvider with ChangeNotifier {
  static const String _storageKey = 'user_listings';
  List<Property> _listings = [];
  bool _isLoading = true;

  PropertyProvider() {
    _loadListings();
  }

  List<Property> get listings => _listings;
  bool get isLoading => _isLoading;

  Future<void> _loadListings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listingsJson = prefs.getStringList(_storageKey) ?? [];
      _listings = listingsJson
          .map((item) => Property.fromJson(jsonDecode(item)))
          .toList();
    } catch (e) {
      debugPrint('Error loading listings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addListing(Property property) async {
    _listings.insert(0, property);
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final listingsJson = _listings
          .map((item) => jsonEncode(item.toJson()))
          .toList();
      await prefs.setStringList(_storageKey, listingsJson);
    } catch (e) {
      debugPrint('Error saving listing: $e');
    }
  }

  List<Property> getFilteredListings({
    ListingType? listingType,
    PropertyType? propertyType,
    String? searchQuery,
    RangeValues? priceRange,
    int? bedrooms,
    int? bathrooms,
    bool? verifiedOnly,
    String? location,
  }) {
    return _listings.where((p) {
      if (listingType != null && p.listingType != listingType) return false;
      if (propertyType != null && p.propertyType != propertyType) return false;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        if (!p.title.toLowerCase().contains(query) && 
            !p.address.toLowerCase().contains(query) &&
            !p.description.toLowerCase().contains(query)) {
          return false;
        }
      }
      if (priceRange != null) {
        if (p.price < priceRange.start || p.price > priceRange.end) return false;
      }
      if (bedrooms != null && bedrooms > 0 && p.bedrooms < bedrooms) return false;
      if (bathrooms != null && bathrooms > 0 && p.bathrooms < bathrooms) return false;
      if (verifiedOnly == true && !p.isVerified) return false;
      if (location != null && location != 'All Locations' && !p.address.contains(location)) return false;
      return true;
    }).toList();
  }
}
