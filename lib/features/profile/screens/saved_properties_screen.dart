import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/favorites_provider.dart';
import '../../dashboard/widgets/property_card.dart';

class SavedPropertiesScreen extends StatelessWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Saved Properties',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favoritesProvider, child) {
          if (favoritesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final savedIds = favoritesProvider.savedIds.toList();

          if (savedIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_outline,
                    size: 80,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No saved properties yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap the heart icon to save your favorite properties',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => context.go('/properties'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Explore Properties'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: savedIds.length,
            itemBuilder: (context, index) {
              final propertyId = savedIds[index];
              // In a real app, we'd fetch property details by ID. 
              // For now, we'll mock a property using the ID.
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: PropertyCard(
                  id: propertyId,
                  title: _getMockTitle(propertyId),
                  address: _getMockLocation(propertyId),
                  price: _getMockPrice(propertyId),
                  imageUrl: _getMockImage(propertyId),
                  bedrooms: (index % 3) + 2,
                  bathrooms: (index % 2) + 1,
                  isVerified: index % 2 == 0,
                  onFavorite: () => favoritesProvider.removeFavorite(propertyId),
                  onTap: () => context.push('/property/$propertyId'),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _getMockTitle(String id) {
    final titles = [
      'Modern Luxury Villa',
      'Cozy Apartment in Ikeja',
      'Spacious Family House',
      'Penthouse with Ocean View',
      'The Edge - Prime Duplex'
    ];
    return titles[int.parse(id) % titles.length];
  }

  String _getMockLocation(String id) {
    final locations = [
      'Lekki Phase 1, Lagos',
      'Ikeja GRA, Lagos',
      'Victoria Island, Lagos',
      'Asokoro, Abuja',
      'Maitama, Abuja'
    ];
    return locations[int.parse(id) % locations.length];
  }

  String _getMockPrice(String id) {
    final prices = [
      '₦45,000,000',
      '₦750,000/yr',
      '₦120,000,000',
      '₦250,000,000',
      '₦85,000,000'
    ];
    return prices[int.parse(id) % prices.length];
  }

  String _getMockImage(String id) {
     return 'https://picsum.photos/seed/\${id}property/800/600';
  }
}
