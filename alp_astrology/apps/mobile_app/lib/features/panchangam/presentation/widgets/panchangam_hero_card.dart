import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../mappers/panchangam_display_mapper.dart';
import '../models/panchangam_place.dart';
import '../utils/panchangam_timing_utils.dart';

/// Today-at-a-glance summary below the date navigator.
class PanchangamHeroCard extends StatelessWidget {
  const PanchangamHeroCard({
    required this.result,
    required this.selectedDate,
    required this.isEnglish,
    required this.clockTick,
    required this.place,
    super.key,
  });

  final PanchangamDayResult result;
  final DateTime selectedDate;
  final bool isEnglish;
  final DateTime clockTick;
  final PanchangamPlace place;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final tamilDate = PanchangamDisplayMapper.tamilMonthWithDay(
      englishMonth: result.tamilMonth.primary,
      dayText: result.tamilMonth.secondary,
      isEnglish: isEnglish,
    );
    final weekday = PanchangamDisplayMapper.weekday(
      result.weekday.primary,
      isEnglish: isEnglish,
    );
    final nakshatra = AstrologyDisplayMapper.nakshatra(
      result.nakshatra.primary,
      isEnglish: isEnglish,
    );
    final tithi = PanchangamDisplayMapper.tithiLabel(
      result.tithi.primary,
      isEnglish: isEnglish,
    );
    final bird = PanchangamDisplayMapper.bird(
      result.panchaPakshiBird.primary,
      isEnglish: isEnglish,
    );
    final activity = PanchangamDisplayMapper.activity(
      result.panchaPakshiActivity.primary,
      isEnglish: isEnglish,
    );
    final inRahu = PanchangamTimingUtils.isActiveSlot(
      selectedDate: selectedDate,
      start: result.rahuKalam.start,
      end: result.rahuKalam.end,
      timezoneOffsetHours: EphemerisBirthInput.resolveTimezoneOffsetHours(
        place.timezone,
      ),
      referenceNow: clockTick,
    );
    final placeLabel = place.label?.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$tamilDate · $weekday',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AlpBrandColors.homeGold,
                          height: 1.2,
                        ),
                      ),
                      if (placeLabel != null && placeLabel.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          placeLabel,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AlpBrandColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (inRahu)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEF9A9A)),
                    ),
                    child: Text(
                      isEnglish ? 'Rahu active' : 'ராகு நேரம்',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFC62828),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SunMiniChip(
                    icon: Icons.wb_sunny_rounded,
                    label: isEnglish ? 'Sunrise' : 'உதயம்',
                    value: timeFormat.format(result.sunrise),
                    color: const Color(0xFFF57C00),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SunMiniChip(
                    icon: Icons.nights_stay_rounded,
                    label: isEnglish ? 'Sunset' : 'அஸ்தமனம்',
                    value: timeFormat.format(result.sunset),
                    color: const Color(0xFF3949AB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoPill(
                    label: isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
                    value: nakshatra,
                    subtitle: _formatEndTime(result.nakshatra, isEnglish),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoPill(
                    label: isEnglish ? 'Tithi' : 'திதி',
                    value: tithi,
                    subtitle: _formatEndTime(result.tithi, isEnglish),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _InfoPill(
              label: isEnglish ? 'Pancha Pakshi' : 'பஞ்ச பட்சி',
              value: '$bird · $activity',
              subtitle: _formatEndTime(result.panchaPakshiActivity, isEnglish),
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  static String? _formatEndTime(PanchangamValue value, bool isEnglish) {
    if (value.endAt != null) {
      final formatted =
          PanchangamDisplayMapper.formatPanchangaInstant(value.endAt!);
      return isEnglish ? 'Ends $formatted' : 'முடிவு $formatted';
    }
    if (value.secondary != null && value.secondary!.isNotEmpty) {
      return (isEnglish ? 'Ends ' : 'முடிவு ') + value.secondary!;
    }
    return null;
  }
}

class _SunMiniChip extends StatelessWidget {
  const _SunMiniChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AlpBrandColors.homeCream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AlpBrandColors.homeGoldBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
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

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.value,
    this.subtitle,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final String? subtitle;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AlpBrandColors.homeGoldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.homeGold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
              height: 1.2,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
