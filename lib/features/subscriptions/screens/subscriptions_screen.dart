import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/services/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/paystack_modal.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  bool _annual = false;
  int? _openFaq;

  static const _faqs = [
    [
      'Can I upgrade or downgrade my plan?',
      'Yes. You can switch plans at any time. Upgrades take effect immediately; downgrades apply at the start of your next billing cycle.'
    ],
    [
      'What are premium listings and boosts?',
      'Premium listings appear at the top of search results, while boosts give a property extra visibility for a limited period.'
    ],
    [
      'What happens if I reach my listing limit?',
      "You'll be prompted to upgrade to a higher plan to publish more properties. Existing listings stay live."
    ],
    [
      'How are payments processed?',
      'Payments are securely processed via Paystack. We accept all major debit and credit cards.'
    ],
  ];

  int _displayPrice(Plan p) => _annual ? (p.price * 0.8).round() : p.price;

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final myCount = context.watch<PropertyProvider>().myListings.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        const SizedBox(height: 8),
        const Center(
          child: Text('Choose Your Plan',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text('Scale your real estate business with the right tools',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 20),
        _billingToggle(),
        const SizedBox(height: 20),
        _currentPlanCard(sub, myCount),
        const SizedBox(height: 20),
        ...kPlans.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _planCard(context, p, sub),
            )),
        const SizedBox(height: 8),
        _crossBenefits(),
        const SizedBox(height: 24),
        const Text('Frequently Asked Questions',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary)),
        const SizedBox(height: 12),
        ...List.generate(_faqs.length, (i) => _faqItem(i)),
      ],
    );
  }

  Widget _billingToggle() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _toggleSeg('Monthly', !_annual, () => setState(() => _annual = false)),
            _toggleSeg('Annual', _annual, () => setState(() => _annual = true),
                badge: 'Save 20%'),
          ],
        ),
      ),
    );
  }

  Widget _toggleSeg(String label, bool active, VoidCallback onTap, {String? badge}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(badge,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _currentPlanCard(SubscriptionProvider sub, int myCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.navyGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CURRENT PLAN',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 12,
                            letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(sub.plan.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800)),
                    if (sub.renewsAt != null)
                      Text('Renews ${DateFormat('MMM d, yyyy').format(sub.renewsAt!)}',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12)),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _usageChip('$myCount/${sub.listingLimit}', 'Listings used'),
              const SizedBox(width: 10),
              _usageChip('${sub.premiumRemaining}/${sub.premiumLimit}', 'Premium left'),
              const SizedBox(width: 10),
              _usageChip('${sub.boostsRemaining}/${sub.boostLimit}', 'Boosts left'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _usageChip(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  IconData _planIcon(String id) {
    switch (id) {
      case 'silver':
        return Icons.star_outline;
      case 'bronze':
        return Icons.military_tech_outlined;
      case 'gold':
        return Icons.workspace_premium_outlined;
      default:
        return Icons.auto_awesome;
    }
  }

  Widget _planCard(BuildContext context, Plan p, SubscriptionProvider sub) {
    final isCurrent = p.id == sub.planId;
    final currentRank = kPlans.indexWhere((x) => x.id == sub.planId);
    final thisRank = kPlans.indexWhere((x) => x.id == p.id);
    final price = _displayPrice(p);

    String cta;
    if (isCurrent) {
      cta = 'Current Plan';
    } else if (p.id == 'free') {
      cta = 'Downgrade';
    } else if (thisRank > currentRank) {
      cta = 'Upgrade';
    } else {
      cta = 'Switch Plan';
    }

    final card = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: p.popular ? AppColors.primary : AppColors.borderLight,
            width: p.popular ? 1.5 : 1),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(_planIcon(p.id),
                color: p.popular ? AppColors.primary : AppColors.secondary),
          ),
          const SizedBox(height: 14),
          Text(p.name,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 2),
          Text(p.tagline,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₦${NumberFormat.decimalPattern().format(price)}',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
              Text(_annual ? '/mo, billed annually' : '/month',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          ...p.features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 18, color: AppColors.success),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(f,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.secondary))),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: isCurrent
                ? OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border)),
                    child: const Text('Current Plan',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                : p.popular
                    ? ElevatedButton(
                        onPressed: () => _choosePlan(context, p, sub),
                        child: Text(cta))
                    : OutlinedButton(
                        onPressed: () => _choosePlan(context, p, sub),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                            side: const BorderSide(color: AppColors.border)),
                        child: Text(cta)),
          ),
        ],
      ),
    );

    if (!p.popular) return card;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: const EdgeInsets.only(top: 10), child: card),
        Positioned(
          top: -2,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('Most Popular',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _choosePlan(
      BuildContext context, Plan p, SubscriptionProvider sub) async {
    final billing = _annual ? 'annual' : 'monthly';
    final messenger = ScaffoldMessenger.of(context);

    if (p.id == 'free') {
      try {
        await sub.subscribe('free');
        messenger.showSnackBar(
            const SnackBar(content: Text('You are now on the Free Plan.')));
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
      return;
    }

    // Real Paystack: open the secure checkout, then verify on return.
    if (sub.paystackEnabled) {
      try {
        final init = await sub.initializePaystack(p.id, billing: billing);
        final url = init['authorizationUrl'] as String;
        final reference = init['reference'] as String;
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        if (!context.mounted) return;
        await _verifyDialog(context, sub, reference, p.name);
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
      return;
    }

    // Dev fallback (no Paystack keys) — simulated modal.
    final price = _displayPrice(p) * (_annual ? 12 : 1);
    final ok = await PaystackModal.show(
      context,
      bundleName: _annual ? '${p.name} (Annual)' : p.name,
      price: price,
      descriptor: _annual ? 'Billed annually' : 'Billed monthly',
      successText: '${p.name} activated — enjoy your new plan!',
    );
    if (ok == true) {
      try {
        await sub.subscribe(p.id, billing: billing);
        messenger.showSnackBar(SnackBar(
            content: Text('${p.name} activated — enjoy your new plan!')));
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _verifyDialog(BuildContext context, SubscriptionProvider sub,
      String reference, String planName) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool verifying = false;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('Complete payment'),
            content: Text(
                'Finish the payment in your browser, then tap Verify to activate your $planName.'),
            actions: [
              TextButton(
                onPressed: verifying ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: verifying
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        setLocal(() => verifying = true);
                        try {
                          await sub.verifyPaystack(reference);
                          if (ctx.mounted) Navigator.pop(ctx);
                          messenger.showSnackBar(SnackBar(
                              content: Text(
                                  '$planName activated — enjoy your new plan!')));
                        } on ApiException catch (e) {
                          setLocal(() => verifying = false);
                          messenger.showSnackBar(
                              SnackBar(content: Text(e.message)));
                        }
                      },
                child: verifying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Verify'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _crossBenefits() {
    final items = [
      [Icons.business, 'Multiple property listings', 'List dozens to hundreds of properties at once', AppColors.primary],
      [Icons.arrow_upward, 'Premium listings', 'Appear at the top of search results', AppColors.warning],
      [Icons.rocket_launch, 'Listing boosts', 'Extra visibility for your best properties', AppColors.success],
      [Icons.inbox, 'Unlimited property requests', 'Full access to buyer & tenant leads', AppColors.secondaryVariant],
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What you get across all paid plans',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 16),
          ...items.map((it) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: (it[3] as Color).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10)),
                      child: Icon(it[0] as IconData,
                          color: it[3] as Color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it[1] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary)),
                          Text(it[2] as String,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _faqItem(int i) {
    final open = _openFaq == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 12, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            ListTile(
              onTap: () => setState(() => _openFaq = open ? null : i),
              title: Text(_faqs[i][0],
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.secondary)),
              trailing: Icon(open ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textSecondary),
            ),
            if (open)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_faqs[i][1],
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
