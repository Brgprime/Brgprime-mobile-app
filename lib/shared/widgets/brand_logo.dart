import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// White house icon on a primary-blue rounded square — the BRG Prime mark.
class BrandLogo extends StatelessWidget {
  final double size;
  const BrandLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(Icons.home_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}
