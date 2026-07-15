import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/property.dart';
import '../data/mock_data.dart';
import '../constants/app_constants.dart';

/// Filter state mirroring the web `property` store `filterOptions`.
class FilterOptions {
  double minPrice;
  double maxPrice;
  String propertyType; // 'All' or a PropertyType.displayName
  String bedrooms; // 'Any', '1+'...'5+'
  String bathrooms; // 'Any', '1+'...'4+'
  bool verifiedOnly;

  FilterOptions({
    this.minPrice = 100000,
    this.maxPrice = 50000000,
    this.propertyType = 'All',
    this.bedrooms = 'Any',
    this.bathrooms = 'Any',
    this.verifiedOnly = false,
  });

  FilterOptions copy() => FilterOptions(
        minPrice: minPrice,
        maxPrice: maxPrice,
        propertyType: propertyType,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        verifiedOnly: verifiedOnly,
      );
}

class PropertyProvider with ChangeNotifier {
  static const String _storageKey = 'user_listings';

  /// Seeded mock listings + user-created listings (user ones prepended).
  final List<Property> _listings = [...MockData.properties];

  String searchQuery = '';
  String selectedLocation = 'All Locations';
  String selectedTab = 'All';
  FilterOptions filterOptions = FilterOptions();

  PropertyProvider() {
    _loadUserListings();
  }

  List<Property> get listings => _listings;

  Future<void> _loadUserListings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getStringList(_storageKey) ?? [];
      final saved = json.map((s) => Property.fromJson(jsonDecode(s))).toList();
      // User listings sit on top of the seed data.
      _listings.insertAll(0, saved);
    } catch (e) {
      debugPrint('Error loading listings: $e');
    }
    notifyListeners();
  }

  Property? getById(String id) {
    try {
      return _listings.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Property> get featuredListings =>
      _listings.where((p) => p.isVerified).take(6).toList();

  List<Property> get recentListings =>
      _listings.where((p) => p.isRecentlyPosted).take(4).toList();

  List<Property> get myListings =>
      _listings.where((p) => p.isMine).toList();

  /// Tab label → matching listingType key.
  bool _tabMatches(String tab, Property p) {
    switch (tab) {
      case 'All':
        return true;
      case 'Buy':
      case 'Sell':
        return p.listingType == ListingType.sale;
      case 'Rent':
        return p.listingType == ListingType.rent;
      case 'Lease':
        return p.listingType == ListingType.lease;
      case 'Shortlet':
        return p.listingType == ListingType.shortlet;
      case 'Commercial':
        return p.listingType == ListingType.commercialRent ||
            p.listingType == ListingType.commercialSale;
      case 'Land':
        return p.listingType == ListingType.land ||
            p.listingType == ListingType.landLease;
      case 'New Dev':
        return p.listingType == ListingType.sale;
      default:
        return true;
    }
  }

  int _bedroomsMin(String v) => v == 'Any' ? 0 : int.parse(v.replaceAll('+', ''));

  /// Main filtered + sorted result list for the Properties screen.
  List<Property> get filteredListings {
    final q = searchQuery.toLowerCase();
    final result = _listings.where((p) {
      if (q.isNotEmpty &&
          !p.title.toLowerCase().contains(q) &&
          !p.address.toLowerCase().contains(q)) {
        return false;
      }
      if (selectedLocation != 'All Locations' &&
          !p.address.contains(selectedLocation)) {
        return false;
      }
      if (!_tabMatches(selectedTab, p)) return false;
      if (p.price < filterOptions.minPrice || p.price > filterOptions.maxPrice) {
        return false;
      }
      if (filterOptions.propertyType != 'All' &&
          p.propertyType.displayName.toLowerCase() !=
              filterOptions.propertyType.toLowerCase()) {
        return false;
      }
      if (p.bedrooms < _bedroomsMin(filterOptions.bedrooms)) return false;
      if (p.bathrooms < _bedroomsMin(filterOptions.bathrooms)) return false;
      if (filterOptions.verifiedOnly && !p.isVerified) return false;
      return true;
    }).toList();

    // Premium (+2) floats above boosted (+1) above normal.
    result.sort((a, b) => b.visibilityRank.compareTo(a.visibilityRank));
    return result;
  }

  void setSearchQuery(String v) {
    searchQuery = v;
    notifyListeners();
  }

  void setLocation(String v) {
    selectedLocation = v;
    notifyListeners();
  }

  void setTab(String v) {
    selectedTab = v;
    notifyListeners();
  }

  void applyFilters(FilterOptions options) {
    filterOptions = options;
    notifyListeners();
  }

  void resetFilters() {
    filterOptions = FilterOptions();
    notifyListeners();
  }

  void clearSearchAndFilters() {
    searchQuery = '';
    selectedTab = 'All';
    selectedLocation = 'All Locations';
    filterOptions = FilterOptions();
    notifyListeners();
  }

  Future<void> addListing(Property property) async {
    _listings.insert(0, property);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final mine = _listings.where((p) => p.isMine).toList();
      await prefs.setStringList(
        _storageKey,
        mine.map((p) => jsonEncode(p.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('Error saving listing: $e');
    }
  }

  /// Legacy signature kept for older screens still calling it directly.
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
            !p.address.toLowerCase().contains(query)) {
          return false;
        }
      }
      if (priceRange != null &&
          (p.price < priceRange.start || p.price > priceRange.end)) {
        return false;
      }
      if (bedrooms != null && bedrooms > 0 && p.bedrooms < bedrooms) return false;
      if (bathrooms != null && bathrooms > 0 && p.bathrooms < bathrooms) {
        return false;
      }
      if (verifiedOnly == true && !p.isVerified) return false;
      if (location != null && location != 'All Locations' && !p.address.contains(location)) {
        return false;
      }
      return true;
    }).toList();
  }
}
