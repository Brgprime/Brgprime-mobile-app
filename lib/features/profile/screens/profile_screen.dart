import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/favorites_provider.dart';
import '../../../core/providers/subscription_provider.dart';
import '../../../core/utils/support_utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final sub = context.watch<SubscriptionProvider>();
    final myCount = context.watch<PropertyProvider>().myListings.length;
    final saved = context.watch<FavoritesProvider>().savedIds.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero card
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CachedNetworkImage(
                          imageUrl: user.profileImageUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorWidget: (c, _, _) =>
                              Container(width: 64, height: 64, color: AppColors.borderLight),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(user.name,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.secondary)),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.verified,
                                size: 18, color: AppColors.primary),
                          ],
                        ),
                        Text(user.email,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                        Text(user.phone,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20)),
                          child: const Text('BRG Prime Member',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/profile/edit'),
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(user.bio,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const Divider(height: 28, color: AppColors.borderLight),
              Row(
                children: [
                  _stat('$myCount', 'My Listings',
                      () => context.go('/my-listings')),
                  _stat('$saved', 'Saved', () => context.push('/profile/saved')),
                  _stat(DateFormat('MMM\nyyyy').format(user.joinDate),
                      'Member Since', null),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Plan card
        GestureDetector(
          onTap: () => context.push('/subscriptions'),
          child: _card(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.workspace_premium,
                      color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sub.plan.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.secondary)),
                      Text('$myCount of ${sub.listingLimit} listings used',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Text(sub.isPaid ? 'Manage' : 'Upgrade',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
                const Icon(Icons.chevron_right, color: AppColors.primary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _sectionCard('ACCOUNT', [
          _tile(Icons.person_outline, 'Edit Profile',
              () => context.push('/profile/edit')),
          _tile(Icons.shield_outlined, 'Privacy & Security',
              () => context.push('/profile/privacy')),
        ]),
        const SizedBox(height: 16),
        _sectionCard('SUBSCRIPTION', [
          _tile(Icons.bolt_outlined, 'My Plan',
              () => context.push('/subscriptions'),
              trailing: sub.plan.name),
        ]),
        const SizedBox(height: 16),
        _sectionCard('SUPPORT', [
          _tile(Icons.help_outline, 'Help Center',
              () => SupportUtils.launchEmail(context)),
          _tile(Icons.chat_outlined, 'Contact Us (WhatsApp)',
              () => SupportUtils.launchWhatsApp(context)),
          _tile(Icons.description_outlined, 'Terms & Conditions',
              () => context.push('/generic/Terms%20%26%20Conditions')),
          _tile(Icons.privacy_tip_outlined, 'Privacy Policy',
              () => context.push('/generic/Privacy%20Policy')),
          _tile(Icons.info_outline, 'About BRG Prime',
              () => context.push('/generic/About%20BRG%20Prime')),
        ]),
        // Admin entry — only visible to admin-role users
        if (user.isAdmin) ...[
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => context.push('/admin'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.shield_outlined,
                        color: AppColors.error),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin Panel',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondary)),
                        Text('Manage users, listings, revenue & reports',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () async {
              await context.read<UserProvider>().logout();
              if (context.mounted) context.go('/login');
            },
            style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error)),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('BRG Prime v1.0.0',
              style: TextStyle(fontSize: 12, color: AppColors.textLight)),
        ),
      ],
    );
  }

  Widget _stat(String value, String label, VoidCallback? onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Text(value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        child: child,
      );

  Widget _sectionCard(String title, List<Widget> tiles) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: AppColors.textSecondary)),
          ),
          ...tiles,
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap, {String? trailing}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondary)),
            ),
            if (trailing != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(20)),
                child: Text(trailing,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }
}
