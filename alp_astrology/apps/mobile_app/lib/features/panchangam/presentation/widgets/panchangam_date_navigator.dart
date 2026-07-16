import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import 'panchangam_skeleton.dart';

/// Previous / next day selector for Panchangam screens.
class PanchangamDateNavigator extends StatelessWidget {
  const PanchangamDateNavigator({
    required this.selectedDate,
    required this.isEnglish,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
    this.tamilDateLine,
    this.tamilDateLoading = false,
    super.key,
  });

  final DateTime selectedDate;
  final bool isEnglish;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onPickDate;
  final String? tamilDateLine;
  final bool tamilDateLoading;

  bool get _isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = isEnglish
        ? DateFormat('EEEE, d MMMM yyyy')
        : DateFormat('EEEE, d MMMM yyyy', 'ta');
    final displayDate = dateFormat.format(selectedDate);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        12,
        AlpFormLayout.pageH,
        6,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Row(
        children: [
          _NavButton(
            icon: Icons.chevron_left_rounded,
            tooltip: isEnglish ? 'Previous day' : 'முந்தைய நாள்',
            onPressed: onPreviousDay,
          ),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPickDate,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        displayDate,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AlpBrandColors.textPrimary,
                        ),
                      ),
                      if (tamilDateLoading)
                        const PanchangamDateLineSkeleton()
                      else if (tamilDateLine != null &&
                          tamilDateLine!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          tamilDateLine!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.homeGold,
                          ),
                        ),
                      ],
                      if (_isToday) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isEnglish ? 'Today' : 'இன்று',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AlpBrandColors.homeGold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          _NavButton(
            icon: Icons.chevron_right_rounded,
            tooltip: isEnglish ? 'Next day' : 'அடுத்த நாள்',
            onPressed: onNextDay,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, color: AlpBrandColors.homeGold, size: 28),
      style: IconButton.styleFrom(
        backgroundColor: AlpBrandColors.homeGoldLight.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
