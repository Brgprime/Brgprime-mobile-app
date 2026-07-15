import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/models/property.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/price_format.dart';
import '../../core/providers/favorites_provider.dart';

/// Property listing card — ports `PropertyCard.vue`.
class PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;

  const PropertyCard({super.key, required this.property, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final saved = fav.isFavorite(property.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with badges
            Stack(
              children: [
                SizedBox(
                  height: 192,
                  width: double.infinity,
                  child: _image(property.coverImage),
                ),
                // top-left listing type pill
                Positioned(
                  top: 12,
                  left: 12,
                  child: _pill(property.listingType.cardLabel,
                      bg: AppColors.secondary, fg: Colors.white),
                ),
                // top-right verified + heart
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      if (property.isVerified)
                        _pill('Verified',
                            bg: AppColors.success,
                            fg: Colors.white,
                            icon: Icons.verified),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => fav.toggleFavorite(property.id),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            saved ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: saved ? AppColors.error : AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // bottom-left New pill
                if (property.isRecentlyPosted)
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: _pill('New', bg: AppColors.warning, fg: Colors.white),
                  ),
                // bottom-right premium/boosted
                if (property.isPremium || property.isBoosted)
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: _pill(
                      property.isPremium ? 'Premium' : 'Boosted',
                      bg: property.isPremium ? AppColors.warning : AppColors.success,
                      fg: Colors.white,
                      icon: property.isPremium
                          ? Icons.arrow_upward
                          : Icons.rocket_launch,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(property.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.borderLight),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (property.bedrooms > 0) ...[
                        _feature(Icons.bed_outlined, '${property.bedrooms} Beds'),
                        const SizedBox(width: 16),
                        _feature(Icons.bathtub_outlined, '${property.bathrooms} Baths'),
                      ],
                      const Spacer(),
                      if (property.size != null)
                        _feature(Icons.open_in_full,
                            '${property.size!.toInt()}m²'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        PriceFormat.compact(property.price),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary),
                      ),
                      Text(property.listingType.priceSuffix,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      const Spacer(),
                      const Icon(Icons.star, size: 16, color: AppColors.warning),
                      const SizedBox(width: 4),
                      Text(property.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image(String path) {
    if (path.isEmpty) {
      return Container(color: AppColors.borderLight);
    }
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    return CachedNetworkImage(
      imageUrl: path,
      fit: BoxFit.cover,
      placeholder: (c, _) => Container(color: AppColors.borderLight),
      errorWidget: (c, _, _) => Container(color: AppColors.borderLight),
    );
  }

  Widget _feature(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _pill(String text, {required Color bg, required Color fg, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: TextStyle(
                  color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
