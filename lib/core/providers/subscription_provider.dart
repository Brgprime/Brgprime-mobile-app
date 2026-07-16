import 'package:flutter/material.dart';
import '../services/api_client.dart';

/// A subscription plan definition (mirrors web `stores/subscription.js` PLANS).
class Plan {
  final String id;
  final String name;
  final int price; // monthly NGN
  final int listings;
  final int premium;
  final int boosts;
  final bool leads;
  final bool popular;
  final String tagline;
  final List<String> features;

  const Plan({
    required this.id,
    required this.name,
    required this.price,
    required this.listings,
    required this.premium,
    required this.boosts,
    required this.leads,
    this.popular = false,
    required this.tagline,
    required this.features,
  });
}

const List<Plan> kPlans = [
  Plan(
    id: 'free',
    name: 'Free Plan',
    price: 0,
    listings: 3,
    premium: 0,
    boosts: 0,
    leads: false,
    tagline: 'Get started — list up to 3 properties',
    features: [
      'Up to 3 property listings',
      'Standard search placement',
      'In-app messaging',
      'Basic property search',
    ],
  ),
  Plan(
    id: 'silver',
    name: 'Silver Plan',
    price: 18000,
    listings: 55,
    premium: 10,
    boosts: 5,
    leads: true,
    popular: true,
    tagline: 'For active landlords and agents',
    features: [
      'Up to 55 listings',
      '10 premium listings',
      '5 listing boosts',
      'Unlimited property requests (leads)',
      'Priority support',
    ],
  ),
  Plan(
    id: 'bronze',
    name: 'Bronze Plan',
    price: 40000,
    listings: 260,
    premium: 50,
    boosts: 30,
    leads: true,
    tagline: 'For growing real estate businesses',
    features: [
      'Up to 260 listings',
      '50 premium listings',
      '30 listing boosts',
      'Unlimited property requests (leads)',
      'Priority support',
    ],
  ),
  Plan(
    id: 'gold',
    name: 'Gold Plan',
    price: 64000,
    listings: 520,
    premium: 100,
    boosts: 55,
    leads: true,
    tagline: 'For agencies operating at scale',
    features: [
      'Up to 520 listings',
      '100 premium listings',
      '55 listing boosts',
      'Unlimited property requests (leads)',
      'Dedicated account manager',
    ],
  ),
];

class SubscriptionProvider with ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  String _planId = 'free';
  int _premiumUsed = 0;
  int _boostsUsed = 0;
  DateTime? _renewsAt;
  List<Map<String, dynamic>> _history = [];
  int _listingsUsed = 0;
  bool _paystackEnabled = false;

  static Plan getPlan(String id) =>
      kPlans.firstWhere((p) => p.id == id, orElse: () => kPlans.first);

  Plan get plan => getPlan(_planId);
  String get planId => _planId;
  int get listingLimit => plan.listings;
  int get premiumLimit => plan.premium;
  int get boostLimit => plan.boosts;
  bool get hasLeads => plan.leads;
  bool get isPaid => _planId != 'free';
  int get premiumUsed => _premiumUsed;
  int get boostsUsed => _boostsUsed;
  int get premiumRemaining => (premiumLimit - _premiumUsed).clamp(0, premiumLimit);
  int get boostsRemaining => (boostLimit - _boostsUsed).clamp(0, boostLimit);
  DateTime? get renewsAt => _renewsAt;
  List<Map<String, dynamic>> get history => _history;
  int get listingsUsed => _listingsUsed;
  bool get paystackEnabled => _paystackEnabled;

  bool canPostListing(int currentCount) => currentCount < listingLimit;

  Future<void> fetch() async {
    try {
      final res = await _api.get('/subscriptions/me');
      _apply(res.data as Map<String, dynamic>);
    } on ApiException {
      // not logged in
    }
    notifyListeners();
  }

  Future<void> fetchPaystackConfig() async {
    try {
      final res = await _api.get('/payments/paystack/config');
      _paystackEnabled = (res.data as Map)['enabled'] == true;
    } on ApiException {
      _paystackEnabled = false;
    }
    notifyListeners();
  }

  /// Free plan, or a paid plan in dev mode (no Paystack keys).
  Future<void> subscribe(String planId, {String billing = 'monthly'}) async {
    final res = await _api.post('/subscriptions/subscribe',
        body: {'planId': planId, 'billing': billing});
    _apply(res.data as Map<String, dynamic>);
    notifyListeners();
  }

  /// Real Paystack — returns { authorizationUrl, reference, ... }.
  Future<Map<String, dynamic>> initializePaystack(String planId,
      {String billing = 'monthly'}) async {
    final res = await _api.post('/payments/paystack/initialize',
        body: {'planId': planId, 'billing': billing});
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> verifyPaystack(String reference) async {
    final res = await _api.get('/payments/paystack/verify/$reference');
    _apply(res.data as Map<String, dynamic>);
    notifyListeners();
  }

  void _apply(Map<String, dynamic> s) {
    _planId = s['planId'] as String? ?? _planId;
    _premiumUsed = s['premiumUsed'] as int? ?? 0;
    _boostsUsed = s['boostsUsed'] as int? ?? 0;
    final r = s['renewsAt'];
    _renewsAt = r is String ? DateTime.tryParse(r) : null;
    if (s['listingsUsed'] != null) _listingsUsed = s['listingsUsed'] as int;
    if (s['history'] is List) {
      _history = (s['history'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }
  }
}
