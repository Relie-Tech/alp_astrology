import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';

/// Compact badge placed inside the active rasi cell.
class ArpIndicator extends StatelessWidget {
  const ArpIndicator({
    this.label = 'ARP',
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: AlpBrandColors.homeGoldGradient,
        borderRadius: BorderRadius.circular(4),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Text(
        label,
        style: AlpTypography.forLanguage(isEnglish: true).copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1.1,
        ),
      ),
    );
  }
}
