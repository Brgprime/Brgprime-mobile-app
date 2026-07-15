import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/static_content.dart';

class GenericContentScreen extends StatelessWidget {
  final String title;

  const GenericContentScreen({super.key, required this.title});

  String get _content {
    switch (title) {
      case 'Terms & Conditions':
        return StaticContent.termsAndConditions;
      case 'Privacy Policy':
        return StaticContent.privacyPolicy;
      case 'About BRG Prime':
        return StaticContent.aboutBRGPrime;
      default:
        return 'Content for "$title" is coming soon.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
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
            const Text('Last updated: January 2024',
                style: TextStyle(fontSize: 12, color: AppColors.textLight)),
            const SizedBox(height: 16),
            ..._content.split('\n').map((line) {
              if (line.startsWith('### ')) {
                return Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(line.replaceFirst('### ', ''),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary)),
                );
              }
              if (line.trim().isEmpty) return const SizedBox(height: 6);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(line,
                    style: const TextStyle(
                        color: AppColors.textSecondary, height: 1.5)),
              );
            }),
          ],
        ),
      ),
    );
  }
}
