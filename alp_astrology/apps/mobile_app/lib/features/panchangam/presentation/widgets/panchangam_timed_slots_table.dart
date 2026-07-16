import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';

/// ALP-style timed slots table with premium white card styling.
class PanchangamTimedSlotsTable extends StatelessWidget {
  const PanchangamTimedSlotsTable({
    required this.slots,
    required this.valueHeader,
    required this.labelForKey,
    required this.isEnglish,
    super.key,
  });

  final List<PanchangamTimedSlot> slots;
  final String valueHeader;
  final String Function(String labelKey) labelForKey;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm:ss');
    final headerStyle = GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );
    final cellStyle = GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AlpBrandColors.textPrimary,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AlpBrandColors.homeGold,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text('S.No', style: headerStyle, textAlign: TextAlign.center),
                ),
                Expanded(
                  flex: 3,
                  child: Text(valueHeader, style: headerStyle),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    isEnglish ? 'Start' : 'தொடக்கம்',
                    style: headerStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    isEnglish ? 'End' : 'முடிவு',
                    style: headerStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          for (var index = 0; index < slots.length; index++)
            Container(
              decoration: BoxDecoration(
                color: index.isEven
                    ? Colors.white
                    : AlpBrandColors.homeGoldLight.withValues(alpha: 0.08),
                border: Border(
                  bottom: index < slots.length - 1
                      ? BorderSide(color: Colors.black.withValues(alpha: 0.06))
                      : BorderSide.none,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${slots[index].serial}',
                      style: cellStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      labelForKey(slots[index].labelKey),
                      style: cellStyle.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      timeFormat.format(slots[index].start),
                      style: cellStyle.copyWith(
                        fontSize: 11,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      timeFormat.format(slots[index].end),
                      style: cellStyle.copyWith(
                        fontSize: 11,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class PanchangamTimedSlotsLoading extends StatelessWidget {
  const PanchangamTimedSlotsLoading({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AlpBrandColors.homeGold),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class PanchangamTimedSlotsError extends StatelessWidget {
  const PanchangamTimedSlotsError({
    required this.title,
    required this.message,
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AlpBrandColors.homeGold,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
