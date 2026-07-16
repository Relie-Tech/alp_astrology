import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Month navigation header for the calendar view.
class PanchangamMonthNavigator extends StatelessWidget {
  const PanchangamMonthNavigator({
    required this.focusedMonth,
    required this.isEnglish,
    required this.tamilMonthLine,
    required this.loading,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onJumpToToday,
    super.key,
  });

  final DateTime focusedMonth;
  final bool isEnglish;
  final String? tamilMonthLine;
  final bool loading;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onJumpToToday;

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return focusedMonth.year == now.year && focusedMonth.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    final locale = isEnglish ? 'en' : 'ta';
    final monthLabel = DateFormat('MMMM yyyy', locale).format(focusedMonth);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        6,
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
            tooltip: isEnglish ? 'Previous month' : 'முந்தைய மாதம்',
            onPressed: onPreviousMonth,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
                if (loading) ...[
                  const SizedBox(height: 6),
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ] else if (tamilMonthLine != null &&
                    tamilMonthLine!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    tamilMonthLine!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ],
                if (_isCurrentMonth) ...[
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
                      isEnglish ? 'This month' : 'இந்த மாதம்',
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
          _NavButton(
            icon: Icons.today_outlined,
            tooltip: isEnglish ? 'Today' : 'இன்று',
            onPressed: onJumpToToday,
          ),
          _NavButton(
            icon: Icons.chevron_right_rounded,
            tooltip: isEnglish ? 'Next month' : 'அடுத்த மாதம்',
            onPressed: onNextMonth,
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
      icon: Icon(icon, color: AlpBrandColors.homeGold, size: 24),
      style: IconButton.styleFrom(
        backgroundColor: AlpBrandColors.homeGoldLight.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
