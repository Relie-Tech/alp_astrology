import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/alp_share_watermark.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../mappers/panchangam_display_mapper.dart';
import 'horoscope_panchangam_list.dart';

/// Print-style Panchangam layout captured as a share PNG.
class PanchangamShareReport extends StatelessWidget {
  const PanchangamShareReport({
    required this.result,
    required this.selectedDate,
    required this.placeLabel,
    required this.isEnglish,
    super.key,
  });

  final PanchangamDayResult result;
  final DateTime selectedDate;
  final String placeLabel;
  final bool isEnglish;

  static final DateFormat _dateFormat = DateFormat('dd-MMM-yyyy');

  @override
  Widget build(BuildContext context) {
    final font = AlpTypography.forLanguage(isEnglish: isEnglish);
    final dateLabel = _dateFormat.format(selectedDate);

    return AlpShareWatermark(
      child: ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppConstants.appName,
                textAlign: TextAlign.center,
                style: font.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.homeGold,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்',
                textAlign: TextAlign.center,
                style: font.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$dateLabel · $placeLabel',
                textAlign: TextAlign.center,
                style: font.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AlpBrandColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              HoroscopePanchangamList(
                result: result,
                isEnglish: isEnglish,
              ),
              const SizedBox(height: 12),
              _ShareTimingsCard(
                result: result,
                isEnglish: isEnglish,
                font: font,
              ),
              const SizedBox(height: 14),
              const Divider(
                height: 1,
                thickness: 1,
                color: AlpBrandColors.homeGoldBorder,
              ),
              const SizedBox(height: 10),
              const AlpShareBrandFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareTimingsCard extends StatelessWidget {
  const _ShareTimingsCard({
    required this.result,
    required this.isEnglish,
    required this.font,
  });

  final PanchangamDayResult result;
  final bool isEnglish;
  final TextStyle font;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEnglish ? 'Timings' : 'நேரங்கள்',
            style: font.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AlpBrandColors.homeGold,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          _TimingLine(
            label: isEnglish ? 'Rahu Kaalam' : 'ராகு காலம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.rahuKalam),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Yamagandam' : 'எமகண்டம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.yamagandam),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Gulikai Kaalam' : 'குளிகை காலம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.gulikai),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Sunrise' : 'சூரிய உதயம்',
            value: PanchangamDisplayMapper.formatSunTime(result.sunrise),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Sunset' : 'சூரிய அஸ்தமனம்',
            value: PanchangamDisplayMapper.formatSunTime(result.sunset),
            font: font,
          ),
        ],
      ),
    );
  }
}

class _TimingLine extends StatelessWidget {
  const _TimingLine({
    required this.label,
    required this.value,
    required this.font,
  });

  final String label;
  final String value;
  final TextStyle font;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: font.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: font.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
