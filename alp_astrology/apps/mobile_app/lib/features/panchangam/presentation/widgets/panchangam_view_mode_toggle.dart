import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Day / Month segmented control for Panchangam hub.
class PanchangamViewModeToggle extends StatelessWidget {
  const PanchangamViewModeToggle({
    required this.isMonthView,
    required this.isEnglish,
    required this.onChanged,
    super.key,
  });

  final bool isMonthView;
  final bool isEnglish;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AlpResponsive.pageHorizontalPadding(context),
        10,
        AlpResponsive.pageHorizontalPadding(context),
        4,
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
          ),
          boxShadow: AlpBrandColors.homeCardShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: _ModeChip(
                label: isEnglish ? 'Day' : 'நாள்',
                selected: !isMonthView,
                onTap: () => onChanged(false),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _ModeChip(
                label: isEnglish ? 'Month' : 'மாதம்',
                selected: isMonthView,
                onTap: () => onChanged(true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: selected ? AlpBrandColors.homeGoldGradient : null,
            color: selected ? null : Colors.transparent,
            border: selected
                ? Border.all(
                    color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
                  )
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AlpBrandColors.homeGold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
