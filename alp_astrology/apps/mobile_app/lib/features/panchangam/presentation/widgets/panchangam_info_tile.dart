import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/alp_brand_colors.dart';

/// Single label/value cell in Panchangam grids.
class PanchangamInfoTile extends StatelessWidget {
  const PanchangamInfoTile({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AlpBrandColors.homeGold),
            const SizedBox(height: 6),
          ],
          Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AlpBrandColors.homeGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

/// Section header inside tab scroll views.
class PanchangamSectionHeader extends StatelessWidget {
  const PanchangamSectionHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10, top: 4),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AlpBrandColors.homeGold,
        ),
      ),
    );
  }
}

/// Placeholder for tabs whose calculation is not wired yet.
class PanchangamComingSoonPanel extends StatelessWidget {
  const PanchangamComingSoonPanel({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AlpBrandColors.homeGoldGradient,
              ),
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(
                backgroundColor: AlpBrandColors.homeCream,
                child: Icon(icon, size: 32, color: AlpBrandColors.homeGold),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AlpBrandColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
