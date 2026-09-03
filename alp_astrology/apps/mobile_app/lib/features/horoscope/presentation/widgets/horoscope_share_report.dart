import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/alp_share_watermark.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../screens/horoscope_result_screen.dart';
import 'horoscope_charts_summary_strip.dart';

/// Print-style Kundali layout for sharing (brand colors, not legacy pink/blue).
class HoroscopeShareReport extends StatelessWidget {
  const HoroscopeShareReport({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.showRasiPlanetDegrees = true,
    this.showAlpDurationRanges = true,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool showRasiPlanetDegrees;
  final bool showAlpDurationRanges;

  @override
  Widget build(BuildContext context) {
    final bodyFont = AlpTypography.forLanguage(isEnglish: isEnglish);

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
                style: bodyFont.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.homeGold,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              HoroscopeChartsSummaryStrip(
              result: result,
              birthDetails: birthDetails,
              eventMoment: eventMoment,
              isEnglish: isEnglish,
            ),
            const SizedBox(height: 4),
            HoroscopeChartSection(
              result: result,
              birthDetails: birthDetails,
              eventMoment: eventMoment,
              showRasiPlanetDegrees: showRasiPlanetDegrees,
              showAlpDurationRanges: showAlpDurationRanges,
              useDesktopRasiChart: true,
            ),
            const SizedBox(height: 16),
            const Divider(
              height: 1,
              thickness: 1,
              color: AlpBrandColors.homeGoldBorder,
            ),
            const SizedBox(height: 12),
            _ShareInventorFooter(
              isEnglish: isEnglish,
              bodyFont: bodyFont,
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

class _ShareInventorFooter extends StatelessWidget {
  const _ShareInventorFooter({
    required this.isEnglish,
    required this.bodyFont,
  });

  final bool isEnglish;
  final TextStyle bodyFont;

  @override
  Widget build(BuildContext context) {
    final nameStyle = GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: AlpBrandColors.homeGold,
      letterSpacing: 0.4,
    );
    final roleStyle = bodyFont.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AlpBrandColors.textSecondary,
      height: 1.3,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dr. S. Pothuvudaimoorthy', style: nameStyle),
              const SizedBox(height: 2),
              Text(
                isEnglish ? 'ALP Inventor' : 'ALP கண்டுபிடிப்பாளர்',
                style: roleStyle,
              ),
            ],
          ),
        ),
        Text(
          isEnglish ? 'ALP Astrologer' : 'ALP ஜோதிடர்',
          textAlign: TextAlign.right,
          style: roleStyle,
        ),
      ],
    );
  }
}
