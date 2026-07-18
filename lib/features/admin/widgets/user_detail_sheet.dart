import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';

/// Rich admin user-detail bottom sheet (mirrors the web admin modal).
class UserDetailSheet extends StatelessWidget {
  final Map<String, dynamic> base;
  final Map<String, dynamic>? detail;
  final NumberFormat money;
  const UserDetailSheet({
    super.key,
    required this.base,
    required this.detail,
    required this.money,
  });

  dynamic _f(String key) => detail?[key] ?? base[key];

  String _date(dynamic iso) {
    final t = DateTime.tryParse(iso?.toString() ?? '');
    return t == null ? '—' : DateFormat('d MMM yyyy').format(t);
  }

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final name = (_f('name') ?? '').toString();
    final isActive = (_f('status') ?? 'active').toString() == 'active';
    final isAdmin = _f('role') == 'admin';
    final avatar = (_f('profileImageUrl') ?? _f('avatarUrl') ?? '').toString();

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: Text(label,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(value,
                    style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        height: 1.35)),
              ),
            ],
          ),
        );
    Widget pill(String t, Color c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: c.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20)),
          child:
              Text(t, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w700)),
        );
    Widget tile(String v, String l) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.background, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Text(v,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.secondary)),
              Text(l, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ]),
          ),
        );

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        padding: const EdgeInsets.all(20),
        child: ListView(
          controller: controller,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                        color: AppColors.border, borderRadius: BorderRadius.circular(2))),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Icon(Icons.close, size: 22, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
            Row(children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.borderLight,
                backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                child: avatar.isEmpty
                    ? Text(name.isNotEmpty ? name[0] : '?',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: AppColors.secondary))
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.secondary)),
                  Text((_f('email') ?? '').toString(),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, children: [
                    pill(isActive ? 'Active' : 'Disabled',
                        isActive ? AppColors.success : AppColors.error),
                    if (isAdmin) pill('Admin', AppColors.primary),
                    if (_f('emailVerified') == true) pill('Verified', AppColors.primary),
                  ]),
                ]),
              ),
            ]),
            if (d?['bio'] != null && (d!['bio'] as String).isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.background, borderRadius: BorderRadius.circular(10)),
                child: Text('"${d['bio']}"',
                    style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary)),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              tile('${_f('listings') ?? 0}', 'Listings'),
              tile('${d?['saved'] ?? '—'}', 'Saved'),
              tile('${d?['viewings'] ?? '—'}', 'Viewings'),
            ]),
            const SizedBox(height: 16),
            row('Phone', (_f('phone') ?? '—').toString()),
            row('Role', (_f('role') ?? 'user').toString()),
            row('Member since', _date(_f('joinDate'))),
            row('Account created', _date(_f('createdAt'))),
            row('Plan', (_f('plan') ?? '—').toString()),
            if (d?['renewsAt'] != null) row('Renews', _date(d!['renewsAt'])),
            if (d != null) row('Premium used', '${d['premiumUsed']} / ${d['premiumLimit']}'),
            if (d != null) row('Boosts used', '${d['boostsUsed']} / ${d['boostLimit']}'),
            if (d?['listingStatus'] != null)
              row('Listing status',
                  '${d!['listingStatus']['Active']} active · ${d['listingStatus']['Pending']} pending · ${d['listingStatus']['Disabled']} disabled'),
            if (d != null) row('Total spent', '₦${money.format((d['totalSpent'] as num?) ?? 0)}'),
            if (d != null) row('Payments', '${d['transactionsCount']} transaction(s)'),
            if (d != null) row('Forum messages', '${d['forumMessages']}'),
            row('User ID', (_f('id') ?? '').toString()),
            if (d?['recentListings'] != null &&
                (d!['recentListings'] as List).isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Recent listings',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.secondary, fontSize: 13)),
              const SizedBox(height: 8),
              ...(d['recentListings'] as List).map((l) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                        color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                    child: Row(children: [
                      Expanded(
                          child: Text(l['title']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: AppColors.secondary))),
                      Text('₦${money.format((l['price'] as num?) ?? 0)}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ]),
                  )),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
