import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/user_provider.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/providers/property_provider.dart';
import '../../core/providers/subscription_provider.dart';
import '../../core/providers/notifications_provider.dart';
import 'brand_logo.dart';

/// Navy off-canvas navigation drawer — ports `NavSidebar.vue`.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri;
    final path = location.path;
    final type = location.queryParameters['type'];
    final user = context.watch<UserProvider>();
    final favCount = context.watch<FavoritesProvider>().savedIds.length;
    final unread = context.watch<NotificationsProvider>().unreadCount;
    final sub = context.watch<SubscriptionProvider>();
    final myCount = context.watch<PropertyProvider>().myListings.length;

    bool isActive(String p, {String? t}) {
      if (t != null) return path == '/properties' && type == t;
      if (p == '/properties') return path == '/properties' && type == null;
      return path == p;
    }

    void go(String route) {
      Navigator.of(context).pop();
      context.go(route);
    }

    return Drawer(
      width: 288,
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.navyGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    const BrandLogo(size: 40),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BRG Prime',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                        Text('Buy · Sell · Rent · Lease',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    _item(context, Icons.dashboard_outlined, 'Home',
                        isActive('/dashboard'), () => go('/dashboard')),
                    _item(context, Icons.apartment_outlined, 'Properties',
                        isActive('/properties'), () => go('/properties')),
                    _groupLabel('BROWSE'),
                    _item(context, Icons.home_outlined, 'Buy',
                        isActive('', t: 'Buy'), () => go('/properties?type=Buy')),
                    _item(context, Icons.sell_outlined, 'Sell',
                        isActive('', t: 'Sell'), () => go('/properties?type=Sell')),
                    _item(context, Icons.vpn_key_outlined, 'Rent',
                        isActive('', t: 'Rent'), () => go('/properties?type=Rent')),
                    _item(context, Icons.description_outlined, 'Lease',
                        isActive('', t: 'Lease'), () => go('/properties?type=Lease')),
                    _item(context, Icons.nightlight_outlined, 'Shortlet',
                        isActive('', t: 'Shortlet'), () => go('/properties?type=Shortlet')),
                    _item(context, Icons.business_outlined, 'Commercial',
                        isActive('', t: 'Commercial'), () => go('/properties?type=Commercial')),
                    _item(context, Icons.landscape_outlined, 'Land',
                        isActive('', t: 'Land'), () => go('/properties?type=Land')),
                    _item(context, Icons.engineering_outlined, 'New Dev',
                        isActive('', t: 'New Dev'), () => go('/properties?type=New Dev')),
                    _groupLabel('LISTINGS'),
                    _item(context, Icons.add, 'Post a Listing',
                        isActive('/add-listing'), () => go('/add-listing')),
                    _item(context, Icons.assignment_outlined, 'My Listings',
                        isActive('/my-listings'), () => go('/my-listings')),
                    _item(context, Icons.star_outline, 'Saved',
                        isActive('/profile/saved'), () => go('/profile/saved'),
                        badge: favCount > 0 ? favCount : null),
                    _groupLabel('COMMUNITY'),
                    _item(context, Icons.chat_bubble_outline, 'Forum',
                        isActive('/forum'), () => go('/forum')),
                    _groupLabel('ACCOUNT'),
                    _item(context, Icons.workspace_premium_outlined, 'Subscription',
                        isActive('/subscriptions'), () => go('/subscriptions')),
                    _item(context, Icons.notifications_outlined, 'Notifications',
                        isActive('/notifications'), () => go('/notifications'),
                        badge: unread > 0 ? unread : null, badgeColor: AppColors.error),
                    _item(context, Icons.person_outline, 'Profile',
                        isActive('/profile'), () => go('/profile')),
                  ],
                ),
              ),
              // Plan pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: () => go('/subscriptions'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.workspace_premium,
                              color: AppColors.warning, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(sub.plan.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              Text('$myCount/${sub.listingLimit} listings used',
                                  style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right,
                            color: Colors.white.withValues(alpha: 0.5), size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
              // User card + sign out
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => go('/profile'),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white.withValues(alpha: 0.1),
                            backgroundImage:
                                CachedNetworkImageProvider(user.profileImageUrl),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user.name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                                Text('BRG Prime Member',
                                    style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.6),
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () async {
                        await context.read<UserProvider>().logout();
                        if (context.mounted) context.go('/login');
                      },
                      child: Row(
                        children: [
                          Icon(Icons.logout,
                              color: Colors.white.withValues(alpha: 0.7), size: 20),
                          const SizedBox(width: 12),
                          Text('Sign Out',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 8),
        child: Text(text,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0)),
      );

  Widget _item(BuildContext context, IconData icon, String label, bool active,
      VoidCallback onTap,
      {int? badge, Color badgeColor = AppColors.primary}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(icon,
                    size: 20,
                    color: active ? Colors.white : Colors.white.withValues(alpha: 0.6)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(label,
                      style: TextStyle(
                          color: active ? Colors.white : Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500)),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$badge',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
