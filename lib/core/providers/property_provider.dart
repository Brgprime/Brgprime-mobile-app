import 'package:flutter/material.dart';
import '../models/property.dart';
import '../constants/app_constants.dart';
import '../services/api_client.dart';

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
  final ApiClient _api = ApiClient.instance;

  final List<Property> _listings = [];
  final List<Property> _myItems = [];
  bool _loading = false;
  bool _loaded = false;

  String searchQuery = '';
  String selectedLocation = 'All Locations';
  String selectedTab = 'All';
  FilterOptions filterOptions = FilterOptions();

  List<Property> get listings => _listings;
  bool get loading => _loading;
  bool get loaded => _loaded;

  // ── Data loading ────────────────────────────────────────────────────
  Future<void> ensureLoaded() async {
    if (_loaded || _loading) return;
    await fetchListings();
  }

  Future<void> fetchListings() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await _api.get('/properties', query: {'limit': 100});
      final data = (res.data as List).cast<Map<String, dynamic>>();
      _listings
        ..clear()
        ..addAll(data.map(Property.fromJson));
      _loaded = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMine() async {
    final res = await _api.get('/properties/mine');
    final data = (res.data as List).cast<Map<String, dynamic>>();
    _myItems
      ..clear()
      ..addAll(data.map(Property.fromJson));
    notifyListeners();
  }

  Future<Property> fetchById(String id) async {
    final res = await _api.get('/properties/$id');
    final p = Property.fromJson(res.data as Map<String, dynamic>);
    final idx = _listings.indexWhere((e) => e.id == id);
    if (idx >= 0) _listings[idx] = p;
    notifyListeners();
    return p;
  }

  Property? getById(String id) {
    for (final p in _listings) {
      if (p.id == id) return p;
    }
    for (final p in _myItems) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Property> get featuredListings =>
      _listings.where((p) => p.isVerified).take(6).toList();

  List<Property> get recentListings =>
      _listings.where((p) => p.isRecentlyPosted).take(4).toList();

  List<Property> get myListings => _myItems;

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

  /// Create a listing via the API. Throws [ApiException] (e.g. quota reached).
  Future<Property> createListing(Map<String, dynamic> payload) async {
    final res = await _api.post('/properties', body: payload);
    final p = Property.fromJson(res.data as Map<String, dynamic>);
    _listings.insert(0, p);
    _myItems.insert(0, p);
    notifyListeners();
    return p;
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
