import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/favorites_provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../shared/widgets/property_card.dart';

class SavedPropertiesScreen extends StatelessWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final all = context.watch<PropertyProvider>().listings;
    final saved = all.where((p) => fav.isFavorite(p.id)).toList();

    if (saved.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle),
              child: const Icon(Icons.favorite_border,
                  color: AppColors.error, size: 38),
            ),
            const SizedBox(height: 18),
            const Text('No saved properties yet',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary)),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                  'Tap the heart icon on any listing to save it here for quick access later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/properties'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('Explore Properties'),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text('${saved.length} saved ${saved.length == 1 ? 'property' : 'properties'}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.secondary)),
            const Spacer(),
            GestureDetector(
              onTap: () => context.go('/properties'),
              child: const Text('Browse More',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...saved.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: PropertyCard(
                property: p,
                onTap: () => context.push('/property/${p.id}'),
              ),
            )),
      ],
    );
  }
}
