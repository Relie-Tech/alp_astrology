import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/alp_share_watermark.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../mappers/panchangam_display_mapper.dart';
import 'horoscope_panchangam_list.dart';

/// Print-style Panchangam layout captured as a share PNG matching Image 1 reference:
/// 1. Panchanga angas (HoroscopePanchangamList)
/// 2. Timings (Rahu, Yama, Gulikai, Brahma Muhurta)
/// 3. Deities & Associations (Nakshatra/Tithi/Karana Devatas & Soonya Rasis)
/// 4. Calendar & Sun/Moon details (Tamil Year, Solar/Lunar month, Ritu, Hora, Sunrise, Sunset, Ayanamsa)
/// 5. S.POTHUVUDAIMOORTHY / ALP Inventor / ALP Astrologer signature
/// 6. Watermark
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
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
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
              // Section 1: Core Panchanga Angas
              HoroscopePanchangamList(
                result: result,
                isEnglish: isEnglish,
              ),
              const SizedBox(height: 12),
              // Section 2: Timings
              _ShareTimingsCard(
                result: result,
                isEnglish: isEnglish,
                font: font,
              ),
              const SizedBox(height: 12),
              // Section 3: Deities & Associations
              _ShareDeitiesCard(
                result: result,
                isEnglish: isEnglish,
                font: font,
              ),
              const SizedBox(height: 12),
              // Section 4: Calendar & Astronomical details
              _ShareAstroDetailsCard(
                result: result,
                isEnglish: isEnglish,
                font: font,
              ),
              const SizedBox(height: 16),
              // Section 5: Signature & Watermark
              const AlpShareInventorFooter(),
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
            label: isEnglish ? 'Rahu Kaalam' : 'ராகுகாலம்',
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
            label: isEnglish ? 'Brahma Muhurtham' : 'பிரம்ம முகூர்த்தம்',
            value: PanchangamDisplayMapper.formatTimeRange(result.brahmaMuhurta),
            font: font,
          ),
        ],
      ),
    );
  }
}

class _ShareDeitiesCard extends StatelessWidget {
  const _ShareDeitiesCard({
    required this.result,
    required this.isEnglish,
    required this.font,
  });

  final PanchangamDayResult result;
  final bool isEnglish;
  final TextStyle font;

  @override
  Widget build(BuildContext context) {
    final nakshatraName = result.nakshatra.primary;
    final tithiName = result.tithi.primary;
    final karanaName = result.karana.primary;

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
            isEnglish ? 'Deities & Lords' : 'அதிபதிகள் & அதிதேவதைகள்',
            style: font.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AlpBrandColors.homeGold,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          _TimingLine(
            label: isEnglish ? 'Nakshatra Lord' : 'நட்சத்திர அதிபதி',
            value: PanchangamDisplayMapper.planetLord(
              result.nakshatraLord.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Nakshatra Deity' : 'நட்சத்திர அதிதேவதை',
            value: PanchangamDisplayMapper.nakshatraDevata(
              nakshatraName,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Tithi Lord' : 'திதி அதிபதி',
            value: PanchangamDisplayMapper.planetLord(
              result.tithiLord.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Tithi Deity' : 'திதி தேவதை',
            value: PanchangamDisplayMapper.tithiDevata(
              tithiName,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Soonya Rasis' : 'திதி சூன்ய ராசிகள்',
            value: PanchangamDisplayMapper.tithiSoonyaRasis(
              tithiName,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Karana Lord' : 'கரண அதிபதி',
            value: PanchangamDisplayMapper.karanaLord(
              karanaName,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Karana Deity' : 'கரண தேவதை',
            value: PanchangamDisplayMapper.karanaDevata(
              karanaName,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
        ],
      ),
    );
  }
}

class _ShareAstroDetailsCard extends StatelessWidget {
  const _ShareAstroDetailsCard({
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
            isEnglish ? 'Calendar & Solar Details' : 'வருடம் & சூரிய விவரங்கள்',
            style: font.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AlpBrandColors.homeGold,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          _TimingLine(
            label: isEnglish ? 'Tamil Year' : 'தமிழ்வருடம்',
            value: PanchangamDisplayMapper.tamilYear(
              result.tamilYear.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Lunar Month' : 'சந்திர மாதம்',
            value: PanchangamDisplayMapper.tamilMonth(
              result.lunarMonth.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Solar Month' : 'சூரிய மாதம்',
            value: PanchangamDisplayMapper.solarMonth(
              result.solarMonth.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Ritu' : 'ருது',
            value: PanchangamDisplayMapper.ritu(
              result.ritu.primary,
              isEnglish: isEnglish,
            ),
            font: font,
          ),
          _TimingLine(
            label: isEnglish ? 'Hora Lord' : 'ஓரை அதிபதி',
            value: PanchangamDisplayMapper.planetLord(
              result.horaLord.primary,
              isEnglish: isEnglish,
            ),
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
          _TimingLine(
            label: isEnglish ? 'Ayanamsa' : 'அயனாம்சம்',
            value: PanchangamDisplayMapper.formatAyanamsa(result.ayanamsaDegrees),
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
            width: 140,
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
