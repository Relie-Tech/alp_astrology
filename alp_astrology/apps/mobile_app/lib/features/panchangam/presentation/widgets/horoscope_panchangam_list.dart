import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';

import '../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../mappers/panchangam_display_mapper.dart';

/// Desktop ALP-style Panchangam list for the horoscope result tab.
class HoroscopePanchangamList extends StatelessWidget {
  const HoroscopePanchangamList({
    required this.result,
    required this.isEnglish,
    super.key,
  });

  final PanchangamDayResult result;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final nakshatraEnglish = result.nakshatra.primary;
    final rows = <_HoroscopePanchangamRowData>[
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Tamil Year' : 'தமிழ் வருடம்',
        value: PanchangamDisplayMapper.tamilYear(
          result.tamilYear.primary,
          isEnglish: isEnglish,
        ),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Tamil Month' : 'தமிழ் மாதம்',
        value: PanchangamDisplayMapper.tamilMonthWithDay(
          englishMonth: result.tamilMonth.primary,
          dayText: result.tamilMonth.secondary,
          isEnglish: isEnglish,
        ),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Weekday' : 'கிழமை',
        value: PanchangamDisplayMapper.weekday(
          result.weekday.primary,
          isEnglish: isEnglish,
        ),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
        value: AstrologyDisplayMapper.nakshatra(
          nakshatraEnglish,
          isEnglish: isEnglish,
        ),
        timestamp: _transitionTimestamp(result.nakshatra, isEnglish),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Tithi' : 'திதி',
        value: PanchangamDisplayMapper.tithiLabel(
          result.tithi.primary,
          isEnglish: isEnglish,
        ),
        timestamp: _transitionTimestamp(result.tithi, isEnglish),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Yoga' : 'யோகம்',
        value: PanchangamDisplayMapper.yoga(
          result.yoga.primary,
          isEnglish: isEnglish,
        ),
        timestamp: _transitionTimestamp(result.yoga, isEnglish),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Karana' : 'கரணம்',
        value: PanchangamDisplayMapper.karana(
          result.karana.primary,
          isEnglish: isEnglish,
        ),
        timestamp: _transitionTimestamp(result.karana, isEnglish),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Pancha Pakshi' : 'பஞ்ச பட்சி',
        value: PanchangamDisplayMapper.bird(
          result.panchaPakshiBird.primary,
          isEnglish: isEnglish,
        ),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish ? 'Activity' : 'செயல்',
        value: PanchangamDisplayMapper.activity(
          result.panchaPakshiActivity.primary,
          isEnglish: isEnglish,
        ),
        timestamp: _transitionTimestamp(result.panchaPakshiActivity, isEnglish),
      ),
      _HoroscopePanchangamRowData(
        label: isEnglish
            ? 'Nakshatra Name Syllables'
            : 'நட்சத்திர நாம எழுத்துக்கள்',
        value: isEnglish
            ? PanchangamDisplayMapper.nakshatraSyllables(
                nakshatraEnglish,
                isEnglish: true,
              )
            : PanchangamDisplayMapper.nakshatraSyllables(
                nakshatraEnglish,
                isEnglish: false,
              ),
      ),
    ];

    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            _HoroscopePanchangamRow(
              data: rows[index],
              labelFont: labelFont,
            ),
            if (index < rows.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
              ),
          ],
        ],
      ),
    );
  }

  static String? _transitionTimestamp(PanchangamValue value, bool isEnglish) {
    if (value.endAt != null) {
      final instant =
          PanchangamDisplayMapper.formatPanchangaInstant(value.endAt!);
      return isEnglish ? 'Ends $instant' : 'முடிவு $instant';
    }
    if (value.secondary != null && value.secondary!.isNotEmpty) {
      return (isEnglish ? 'Ends ' : 'முடிவு ') + value.secondary!;
    }
    return null;
  }
}

class _HoroscopePanchangamRowData {
  const _HoroscopePanchangamRowData({
    required this.label,
    required this.value,
    this.timestamp,
  });

  final String label;
  final String value;
  final String? timestamp;
}

class _HoroscopePanchangamRow extends StatelessWidget {
  const _HoroscopePanchangamRow({
    required this.data,
    required this.labelFont,
  });

  final _HoroscopePanchangamRowData data;
  final TextStyle labelFont;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.label,
            style: labelFont.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.homeGold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.value,
            style: labelFont.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AlpBrandColors.textPrimary,
              height: 1.2,
            ),
          ),
          if (data.timestamp != null) ...[
            const SizedBox(height: 4),
            Text(
              data.timestamp!,
              style: labelFont.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AlpBrandColors.textSecondary,
                height: 1.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Scrollable Panchangam body with optional timing appendix for horoscope tab.
class HoroscopePanchangamScroll extends StatelessWidget {
  const HoroscopePanchangamScroll({
    required this.result,
    required this.isEnglish,
    this.showTimingsAppendix = true,
    super.key,
  });

  final PanchangamDayResult result;
  final bool isEnglish;
  final bool showTimingsAppendix;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AlpResponsive.pageHorizontalPadding(context),
        6,
        AlpResponsive.pageHorizontalPadding(context),
        AlpFormLayout.sectionGap,
      ),
      children: [
        HoroscopePanchangamList(
          result: result,
          isEnglish: isEnglish,
        ),
        if (showTimingsAppendix) ...[
          const SizedBox(height: 12),
          _TimingsAppendix(
            result: result,
            isEnglish: isEnglish,
          ),
        ],
      ],
    );
  }
}

class _TimingsAppendix extends StatelessWidget {
  const _TimingsAppendix({
    required this.result,
    required this.isEnglish,
  });

  final PanchangamDayResult result;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEnglish ? 'Timings' : 'நேரங்கள்',
            style: labelFont.copyWith(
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
            labelFont: labelFont,
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFD32F2F),
          ),
          _TimingLine(
            label: isEnglish ? 'Yamagandam' : 'எமகண்டம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.yamagandam),
            labelFont: labelFont,
            icon: Icons.schedule_rounded,
            iconColor: const Color(0xFFE65100),
          ),
          _TimingLine(
            label: isEnglish ? 'Gulikai Kaalam' : 'குளிகை காலம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.gulikai),
            labelFont: labelFont,
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF2E7D32),
          ),
          _TimingLine(
            label: isEnglish ? 'Sunrise' : 'சூரிய உதயம்',
            value: PanchangamDisplayMapper.formatSunTime(result.sunrise),
            labelFont: labelFont,
            icon: Icons.wb_sunny_rounded,
            iconColor: const Color(0xFFF57C00),
          ),
          _TimingLine(
            label: isEnglish ? 'Sunset' : 'சூரிய அஸ்தமனம்',
            value: PanchangamDisplayMapper.formatSunTime(result.sunset),
            labelFont: labelFont,
            icon: Icons.nightlight_round,
            iconColor: const Color(0xFF5C6BC0),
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
    required this.labelFont,
    this.icon,
    this.iconColor,
  });

  final String label;
  final String value;
  final TextStyle labelFont;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: iconColor ?? AlpBrandColors.homeGold),
            const SizedBox(width: 6),
          ],
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: labelFont.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: labelFont.copyWith(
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
