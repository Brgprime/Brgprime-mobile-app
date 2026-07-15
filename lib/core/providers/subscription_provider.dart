import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  String _planId = 'free';
  int _premiumUsed = 0;
  int _boostsUsed = 0;
  DateTime? _renewsAt;
  List<Map<String, dynamic>> _history = [];

  SubscriptionProvider() {
    _load();
  }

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

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _planId = prefs.getString('sub_plan') ?? 'free';
    _premiumUsed = prefs.getInt('sub_premium_used') ?? 0;
    _boostsUsed = prefs.getInt('sub_boosts_used') ?? 0;
    final r = prefs.getString('sub_renews_at');
    _renewsAt = r != null ? DateTime.tryParse(r) : null;
    final h = prefs.getString('sub_history');
    if (h != null) {
      _history = List<Map<String, dynamic>>.from(jsonDecode(h));
    }
    notifyListeners();
  }

  bool canPostListing(int currentCount) => currentCount < listingLimit;

  Future<void> subscribe(String planId) async {
    final p = getPlan(planId);
    _planId = planId;
    _premiumUsed = 0;
    _boostsUsed = 0;
    if (planId != 'free') {
      _renewsAt = DateTime.now().add(const Duration(days: 30));
      _history.insert(0, {
        'plan': p.name,
        'amount': p.price,
        'date': DateTime.now().toIso8601String(),
      });
      if (_history.length > 50) _history = _history.sublist(0, 50);
    } else {
      _renewsAt = null;
    }
    await _persist();
    notifyListeners();
  }

  Future<bool> usePremium() async {
    if (premiumRemaining <= 0) return false;
    _premiumUsed++;
    await _persist();
    notifyListeners();
    return true;
  }

  Future<bool> useBoost() async {
    if (boostsRemaining <= 0) return false;
    _boostsUsed++;
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sub_plan', _planId);
    await prefs.setInt('sub_premium_used', _premiumUsed);
    await prefs.setInt('sub_boosts_used', _boostsUsed);
    if (_renewsAt != null) {
      await prefs.setString('sub_renews_at', _renewsAt!.toIso8601String());
    } else {
      await prefs.remove('sub_renews_at');
    }
    await prefs.setString('sub_history', jsonEncode(_history));
  }
}
