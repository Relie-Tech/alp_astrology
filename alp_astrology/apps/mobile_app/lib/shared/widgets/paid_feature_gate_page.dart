import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../features/purchase/presentation/pages/purchase_page.dart';
import '../../theme/alp_brand_colors.dart';
import 'alp_gradient_app_bar.dart';
import 'alp_responsive_screen.dart';
import 'app_language_builder.dart';

/// Placeholder shown when a feature requires paid unlock.
class PaidFeatureGatePage extends StatelessWidget {
  const PaidFeatureGatePage({
    required this.titleEnglish,
    required this.titleTamil,
    super.key,
  });

  final String titleEnglish;
  final String titleTamil;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final title = isEnglish ? titleEnglish : titleTamil;
        final bodyFont =
            AlpTypography.forLanguage(isEnglish: isEnglish);

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AlpGradientAppBar(title: title),
          body: AlpResponsiveScreen(
            top: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AlpBrandColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 36,
                        color: AlpBrandColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isEnglish
                          ? 'Only available in paid version'
                          : 'Paid version-ல மட்டும் கிடைக்கும்',
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AlpBrandColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isEnglish
                          ? 'Unlock the advanced version to access this feature.'
                          : 'இந்த வசதிக்கு advanced version unlock செய்யுங்கள்.',
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AlpBrandColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PurchasePage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                      label: Text(
                        isEnglish ? 'Go to Purchase' : 'கொள்முதல் பக்கம்',
                        style: bodyFont.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AlpBrandColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
