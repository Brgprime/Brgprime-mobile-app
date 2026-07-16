import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/data/nigerian_locations.dart';
import '../../../shared/widgets/property_card.dart';
import '../widgets/filter_modal.dart';

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  final _searchController = TextEditingController();
  bool _gridView = true;
  bool _appliedQueryType = false;

  static const _tabs = [
    'All', 'Buy', 'Sell', 'Rent', 'Lease', 'Shortlet', 'Commercial', 'Land', 'New Dev'
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<PropertyProvider>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<PropertyProvider>();

    // Apply ?type= query once on first build.
    if (!_appliedQueryType) {
      final type = GoRouterState.of(context).uri.queryParameters['type'];
      if (type != null && _tabs.contains(type)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          store.setTab(type);
        });
      }
      _appliedQueryType = true;
    }

    final results = store.filteredListings;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            children: [
              // Search
              TextField(
                controller: _searchController,
                onChanged: store.setSearchQuery,
                decoration: const InputDecoration(
                  hintText: 'Search properties...',
                  prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              // Location + Filter
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: store.selectedLocation,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          style: const TextStyle(
                              color: AppColors.secondary, fontSize: 14),
                          items: ['All Locations', ...NigerianLocationsData.nigerianLocations]
                              .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                              .toList(),
                          onChanged: (v) => store.setLocation(v ?? 'All Locations'),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => FilterModal.show(
                      context,
                      initial: store.filterOptions,
                      onApply: store.applyFilters,
                      onReset: store.resetFilters,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      minimumSize: const Size(0, 52),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    icon: const Icon(Icons.tune, size: 18),
                    label: const Text('Filter'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Tabs
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final t = _tabs[i];
                    final active = store.selectedTab == t;
                    return GestureDetector(
                      onTap: () => store.setTab(t),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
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
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('${results.length} properties found',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary)),
                  const Spacer(),
                  _viewToggle(Icons.grid_view, _gridView,
                      () => setState(() => _gridView = true)),
                  const SizedBox(width: 8),
                  _viewToggle(Icons.view_list, !_gridView,
                      () => setState(() => _gridView = false)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: (store.loading && store.listings.isEmpty)
              ? const Center(child: CircularProgressIndicator())
              : results.isEmpty
              ? _emptyState(store)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, i) => PropertyCard(
                    property: results[i],
                    onTap: () => context.push('/property/${results[i].id}'),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _viewToggle(IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Icon(icon,
            size: 20, color: active ? Colors.white : AppColors.textSecondary),
      ),
    );
  }

  Widget _emptyState(PropertyProvider store) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, size: 56, color: AppColors.textLight),
          const SizedBox(height: 12),
          const Text('No properties found',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary)),
          const SizedBox(height: 6),
          const Text('Try adjusting your search or filters',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              store.clearSearchAndFilters();
              _searchController.clear();
            },
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
