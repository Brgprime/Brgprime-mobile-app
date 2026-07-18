import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_client.dart';
import '../../../shared/widgets/property_card.dart';

/// Home screen — ports `MainDashboard.vue`.
class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  final _api = ApiClient.instance;
  List<Map<String, dynamic>> _stats = [];
  List<Map<String, dynamic>> _popular = [];

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    try {
      final res = await _api.get('/meta/dashboard-stats');
      final d = res.data as Map<String, dynamic>;
      setState(() {
        _stats = (d['stats'] as List).cast<Map<String, dynamic>>();
        _popular = (d['popularLocations'] as List).cast<Map<String, dynamic>>();
      });
    } on ApiException {/* keep placeholders */}
  }

  Widget _statAt(int i) {
    if (i >= _stats.length) return _stat('—', '');
    return _stat('${_stats[i]['value']}', '${_stats[i]['label']}');
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final propStore = context.watch<PropertyProvider>();
    final featured = propStore.featuredListings;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            // Greeting
            Text(_greeting(),
                style: const TextStyle(
                    fontSize: 15, color: AppColors.textSecondary)),
            Text(user.firstName,
                style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary)),
            const SizedBox(height: 4),
            const Text('What are you looking for today?',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            // Featured header
            Row(
              children: [
                const Text('Featured Listings',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary)),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.go('/properties'),
                  child: Row(
                    children: const [
                      Text('See All',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600)),
                      Icon(Icons.chevron_right,
                          color: AppColors.primary, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...featured.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: PropertyCard(
                    property: p,
                    onTap: () => context.push('/property/${p.id}'),
                  ),
                )),
            const SizedBox(height: 8),
            // Stats grid
            Row(
              children: [
                Expanded(child: _statAt(0)),
                const SizedBox(width: 12),
                Expanded(child: _statAt(1)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statAt(2)),
                const SizedBox(width: 12),
                Expanded(child: _statAt(3)),
              ],
            ),
            const SizedBox(height: 24),
            // Popular locations
            Row(
              children: [
                const Text('Popular Locations',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary)),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.go('/properties'),
                  child: const Text('Explore',
                      style: TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _popular.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _locationCard(context, _popular[i]),
              ),
            ),
          ],
        ),
        // FAB
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'dash-fab',
            onPressed: () => context.push('/add-listing'),
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Post a Listing',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _locImage(String? img) {
    final path = img ?? '';
    if (path.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.cover,
        placeholder: (c, _) => Container(color: AppColors.secondary),
        errorWidget: (c, _, _) => Container(color: AppColors.secondary),
      );
    }
    if (path.startsWith('/properties/')) {
      return Image.asset('assets/images$path',
          fit: BoxFit.cover,
          errorBuilder: (c, _, _) => Container(color: AppColors.secondary));
    }
    return Container(color: AppColors.secondary);
  }

  Widget _locationCard(BuildContext context, Map<String, dynamic> loc) {
    return GestureDetector(
      onTap: () => context.go('/properties'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 180,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _locImage(loc['image']?.toString()),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.secondary.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc['name'],
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16)),
                    Text('${loc['count']}+ listings',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
