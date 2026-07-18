import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/property.dart';
import '../../../core/providers/property_provider.dart';
import '../../../core/providers/favorites_provider.dart';
import '../../../core/utils/price_format.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String propertyId;
  const PropertyDetailsScreen({super.key, required this.propertyId});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  int _activeImage = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PropertyProvider>().getById(widget.propertyId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Property not found',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go('/properties'),
                child: const Text('Browse Properties'),
              ),
            ],
          ),
        ),
      );
    }

    final fav = context.watch<FavoritesProvider>();
    final saved = fav.isFavorite(p.id);
    final images = p.resolvedImages;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              // Hero
              Stack(
                children: [
                  SizedBox(
                    height: 320,
                    width: double.infinity,
                    child: _img(images.isNotEmpty ? images[_activeImage] : ''),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 12,
                    child: _circleBtn(Icons.arrow_back, () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/properties');
                      }
                    }),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    right: 12,
                    child: Row(
                      children: [
                        _circleBtn(saved ? Icons.favorite : Icons.favorite_border,
                            () => fav.toggleFavorite(p.id),
                            iconColor: saved ? AppColors.error : AppColors.secondary),
                        const SizedBox(width: 8),
                        _circleBtn(Icons.share, () {}),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(p.listingType.cardLabel,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              if (images.length > 1)
                SizedBox(
                  height: 70,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(12),
                    itemCount: images.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => setState(() => _activeImage = i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: i == _activeImage
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  width: 2),
                            ),
                            child: _img(images[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.title,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.secondary)),
                        ),
                        if (p.isVerified)
                          const Icon(Icons.verified, color: AppColors.success),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(p.address,
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text('${p.rating} (${p.reviewsCount} reviews)',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondary)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (p.bedrooms > 0) _featuresPanel(p),
                    const SizedBox(height: 16),
                    const Text('Description',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary)),
                    const SizedBox(height: 8),
                    Text(p.description,
                        style: const TextStyle(
                            color: AppColors.textSecondary, height: 1.5)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (p.furnishingStatus != null && p.furnishingStatus != 'N/A')
                          _chip(p.furnishingStatus!),
                        if (p.propertyCondition != null)
                          _chip('${p.propertyCondition} Condition'),
                        if (p.yearBuilt != null) _chip('Built ${p.yearBuilt}'),
                      ],
                    ),
                    if (p.amenities.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text('Amenities',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: p.amenities.map((a) => _amenityChip(a)).toList(),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _agentCard(p),
                  ],
                ),
              ),
            ],
          ),
          // Sticky bottom bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(PriceFormat.compact(p.price),
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                            Text(p.listingType.priceSuffix,
                                style: const TextStyle(
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                        Text(p.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => context.push('/book-viewing?id=${p.id}'),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        padding: const EdgeInsets.symmetric(horizontal: 24)),
                    child: const Text('Book Viewing'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _img(String path) {
    if (path.isEmpty) return Container(color: AppColors.borderLight);
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.cover,
        placeholder: (c, _) => Container(color: AppColors.borderLight),
        errorWidget: (c, _, _) => Container(color: AppColors.borderLight));
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap,
      {Color iconColor = AppColors.secondary}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
            color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _featuresPanel(Property p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _feat(Icons.bed_outlined, '${p.bedrooms}', 'Bedrooms'),
          _feat(Icons.bathtub_outlined, '${p.bathrooms}', 'Bathrooms'),
          if (p.size != null) _feat(Icons.open_in_full, '${p.size!.toInt()}', 'sqm'),
        ],
      ),
    );
  }

  Widget _feat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.secondary)),
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border)),
        child: Text(t,
            style: const TextStyle(fontSize: 12, color: AppColors.secondary)),
      );

  Widget _amenityChip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(t,
            style: const TextStyle(fontSize: 12, color: AppColors.primary)),
      );

  Widget _agentCard(Property p) {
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
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.borderLight,
                backgroundImage: p.agentAvatar.isNotEmpty
                    ? CachedNetworkImageProvider(p.agentAvatar)
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.agentName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary)),
                  const Text('Real Estate Agent',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: const BorderSide(color: AppColors.border)),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text('Message'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      launchUrl(Uri.parse('tel:+2348012345678')),
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
