import 'package:flutter/material.dart';

import '../../../../shared/widgets/alp_share_watermark.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../screens/horoscope_result_screen.dart';
import 'horoscope_charts_summary_strip.dart';

/// Print/share style Kundali layout matching Image 2 reference:
/// 1. Header (Name, DOB, Time, Age, ALP period)
/// 2. V1 Rasi Chart
/// 3. ALP orange banner
/// 4. Hora/Dasha magenta banner
/// 5. 14-Row Table (ALP, ARP, AB, Lagna, Sun..Ketu, Mandi)
/// 6. Navamsa Chart (நவாம்சம்) with center title and ALP marker
/// 7. S.POTHUVUDAIMOORTHY / ALP Inventor / ALP Astrologer signature
/// 8. Watermark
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
    return AlpShareWatermark(
      child: ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const AlpShareInventorFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
