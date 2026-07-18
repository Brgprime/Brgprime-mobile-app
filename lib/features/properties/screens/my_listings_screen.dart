import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/models/property.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/price_format.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  String _tab = 'All';
  static const _tabs = ['All', 'Active', 'Pending', 'Sold'];

  @override
  Widget build(BuildContext context) {
    final all = context.watch<PropertyProvider>().myListings;
    final items = _tab == 'All'
        ? all
        : all.where((p) => p.status == _tab).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('My Listings',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary)),
                  Text('${all.length} properties posted',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/add-listing'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Post New'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: _tabs.map((t) {
            final active = t == _tab;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _tab = t),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: active ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(t,
                      style: TextStyle(
                          color: active ? Colors.white : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 40),
        if (items.isEmpty)
          _emptyState(context)
        else
          ...items.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _listingRow(context, p),
              )),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.assignment_outlined,
            size: 56, color: AppColors.textLight),
        const SizedBox(height: 16),
        const Text('No listings yet',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        const Text('Properties you post will appear here',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => context.push('/add-listing'),
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('Post Your First Listing'),
          ),
        ),
      ],
    );
  }

  Widget _listingRow(BuildContext context, Property p) {
    Color statusColor = p.status == 'Active'
        ? AppColors.success
        : p.status == 'Pending'
            ? AppColors.warning
            : AppColors.secondary;
    return GestureDetector(
      onTap: () => context.push('/property/${p.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 72,
                height: 72,
                child: p.coverImage.startsWith('assets/')
                    ? Image.asset(p.coverImage, fit: BoxFit.cover)
                    : Container(color: AppColors.borderLight),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(p.status,
                            style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary)),
                  Text(p.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text(
                    PriceFormat.withSuffix(p.price, p.listingType),
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
