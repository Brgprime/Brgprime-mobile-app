import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/property_provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_images.dart';
import '../widgets/property_card.dart';
import '../widgets/category_card.dart';
import '../widgets/search_bar_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late String _selectedFilter;
  late List<String> _filters;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    _selectedFilter = 'All';
    _filters = ['All', 'Rent', 'Sale', 'Shortlet', 'Roommate'];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initRoleBasedState();
    });
  }

  void _initRoleBasedState() {
    final userProvider = context.read<UserProvider>();
    setState(() {
      if (userProvider.isBuyer) {
        _filters = ['All', 'Buy', 'Land', 'New Dev', 'Commercial'];
        _selectedFilter = 'Buy';
      } else if (userProvider.isRenter) {
        _filters = ['All', 'Rent', 'Lease', 'Shortlet', 'Commercial'];
        _selectedFilter = 'Rent';
      } else {
        _filters = ['All', 'Buy', 'Sell', 'Rent', 'Lease', 'Shortlet', 'Commercial', 'Land'];
        _selectedFilter = 'All';
      }
    });
  }

  ListingType? _getListingTypeFromFilter(String filter) {
    switch (filter.toLowerCase()) {
      case 'rent': return ListingType.rent;
      case 'sale': return ListingType.sale;
      case 'buy': return ListingType.sale;
      case 'shortlet': return ListingType.shortlet;
      case 'lease': return ListingType.lease;
      case 'land': return ListingType.land;
      case 'commercial': return ListingType.commercialRent;
      default: return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // App Bar with greeting
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Consumer<UserProvider>(
                        builder: (context, userProvider, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back! 👋',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userProvider.isBuyer
                                    ? 'Find your dream property'
                                    : userProvider.isRenter
                                        ? 'Find your perfect space'
                                        : 'Buy. Sell. Rent. Lease.',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push('/notifications');
                      },
                      child: Stack(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SearchBarWidget(
                  onTap: () {
                    context.go('/properties');
                  },
                ),
              ),
            ),

            // Filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: EdgeInsets.only(right: index < _filters.length - 1 ? 10 : 0),
                        child: FilterChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedFilter = filter);
                          },
                          backgroundColor: AppColors.white,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Browse By',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/properties'),
                          child: const Text('See all'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 116,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        CategoryCard(icon: Icons.sell_outlined, label: 'Buy', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.store_outlined, label: 'Sell', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.home_outlined, label: 'Rent', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.assignment_outlined, label: 'Lease', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.nights_stay_outlined, label: 'Shortlet', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.business_outlined, label: 'Commercial', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.landscape_outlined, label: 'Land', onTap: () => context.go('/properties')),
                        CategoryCard(icon: Icons.apartment_outlined, label: 'New Dev', onTap: () => context.go('/properties')),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Featured Properties
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Featured Listings',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          _selectedFilter == 'All' ? 'All types' : _selectedFilter,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => context.go('/properties'),
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),
            ),

            // Property list
            Consumer<PropertyProvider>(
              builder: (context, propertyProvider, child) {
                final listingType = _getListingTypeFromFilter(_selectedFilter);
                final realListings = propertyProvider.getFilteredListings(
                  listingType: listingType,
                );

                final displayCount = (realListings.length + 8).clamp(0, 15);

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < realListings.length) {
                          final property = realListings[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: PropertyCard(
                              imageUrl: property.images.isNotEmpty ? property.images[0] : '',
                              title: property.title,
                              address: property.address,
                              price: '\u20a6${property.price.toStringAsFixed(0)}',
                              bedrooms: property.bedrooms,
                              bathrooms: property.bathrooms,
                              isVerified: property.isVerified,
                              isRecentlyPosted: property.isRecentlyPosted,
                              onTap: () => context.push('/property/${property.id}'),
                              id: property.id,
                            ),
                          );
                        }

                        // Mock fallback
                        final mockIndex = index - realListings.length;
                        final mock = _mockProperties[mockIndex % _mockProperties.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: PropertyCard(
                            imageUrl: AppImages.propertyImage(mockIndex),
                            title: mock['title']!,
                            address: mock['address']!,
                            price: mock['price']!,
                            bedrooms: int.parse(mock['bedrooms']!),
                            bathrooms: int.parse(mock['bathrooms']!),
                            isVerified: mockIndex % 3 == 0,
                            isRecentlyPosted: mockIndex % 4 == 0,
                            onTap: () => context.push('/property/mock_$mockIndex'),
                            id: 'mock_dashboard_$mockIndex',
                          ),
                        );
                      },
                      childCount: displayCount,
                    ),
                  ),
                );
              },
            ),

            // Popular Locations
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Text(
                      'Popular Locations',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: NigerianLocations.lagosLocations.length,
                      itemBuilder: (context, index) {
                        return _LocationCard(
                          location: NigerianLocations.lagosLocations[index],
                          imageUrl: AppImages.picsumPlaceholder(width: 200, height: 150, seed: index + 100),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final String location;
  final String imageUrl;

  const _LocationCard({
    required this.location,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/properties'),
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha:0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.background,
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.background,
                  child: const Icon(Icons.location_on),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha:0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Text(
                  location,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Mock data — diverse listing types
const List<Map<String, String>> _mockProperties = [
  {
    'title': '4 Bedroom Detached Duplex',
    'address': 'Lekki Phase 1, Lagos',
    'price': '\u20a6120,000,000',
    'bedrooms': '4',
    'bathrooms': '4',
    'type': 'For Sale',
  },
  {
    'title': '3 Bedroom Apartment',
    'address': 'Victoria Island, Lagos',
    'price': '\u20a63,500,000/yr',
    'bedrooms': '3',
    'bathrooms': '2',
    'type': 'For Rent',
  },
  {
    'title': 'Luxury Penthouse Suite',
    'address': 'Ikoyi, Lagos',
    'price': '\u20a6350,000/night',
    'bedrooms': '2',
    'bathrooms': '2',
    'type': 'Shortlet',
  },
  {
    'title': 'Grade A Office Space',
    'address': 'Victoria Island, Lagos',
    'price': '\u20a612,000,000/yr',
    'bedrooms': '0',
    'bathrooms': '4',
    'type': 'Commercial Rent',
  },
  {
    'title': '5,000 sqm Land',
    'address': 'Ibeju-Lekki, Lagos',
    'price': '\u20a685,000,000',
    'bedrooms': '0',
    'bathrooms': '0',
    'type': 'Land for Sale',
  },
  {
    'title': '2 Bedroom Terrace',
    'address': 'Sangotedo, Lagos',
    'price': '\u20a62,200,000/yr',
    'bedrooms': '2',
    'bathrooms': '2',
    'type': 'For Lease',
  },
  {
    'title': 'Luxury 5 Bedroom Mansion',
    'address': 'Banana Island, Lagos',
    'price': '\u20a6850,000,000',
    'bedrooms': '5',
    'bathrooms': '6',
    'type': 'For Sale',
  },
  {
    'title': 'Mini Flat (Self Contain)',
    'address': 'Yaba, Lagos',
    'price': '\u20a6950,000/yr',
    'bedrooms': '1',
    'bathrooms': '1',
    'type': 'For Rent',
  },
];
