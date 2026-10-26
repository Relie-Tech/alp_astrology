import 'package:alp_engine/alp_engine.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import 'astrology_display_mapper.dart';

/// Data model representing the exact centered identity and ALP lagna block
/// above the Rasi chart matching the official reference layout.
class HoroscopeChartsSummaryData {
  const HoroscopeChartsSummaryData({
    required this.namePrefix,
    required this.clientDetails,
    required this.ageLine,
    this.alpPadaTitle,
    this.alpPadaRange,
    this.alpSignTitle,
    this.alpSignRange,
  });

  final String namePrefix;
  final String clientDetails;
  final String ageLine;
  final String? alpPadaTitle;
  final String? alpPadaRange;
  final String? alpSignTitle;
  final String? alpSignRange;
}

/// Centered identity and ALP lagna header above the rasi chart.
abstract final class HoroscopeChartsSummaryMapper {
  static const _ageService = AgeCalculationService();
  static final DateFormat _birthDateFormat = DateFormat('d-M-yyyy');
  static final DateFormat _birthTimeFormat = DateFormat('H:m:s');
  static final DateFormat _rangeFormat = DateFormat('dd-MMM-yyyy HH:mm:ss');

  /// Resolves the structured summary data for the chart header.
  static HoroscopeChartsSummaryData getData({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) {
    final birthMoment = birthDetails.dateTimeOfBirth;
    final age = _ageService.calculate(
      birthDateTime: birthMoment,
      currentDateTime: eventMoment,
    );

    final date = _birthDateFormat.format(birthMoment);
    final time = _birthTimeFormat.format(birthMoment);
    final place = birthDetails.city.trim().toUpperCase();
    final years = age.years.toString().padLeft(2, '0');
    final months = age.months.toString().padLeft(2, '0');
    final days = age.days.toString().padLeft(2, '0');

    final namePrefix = 'Name  ';
    final clientDetails = '${result.clientName.trim().toUpperCase()}, $date $time, $place';
    final ageLine = 'Age: ${years}y ${months}m ${days}d,';

    String? alpPadaTitle;
    String? alpPadaRange;
    String? alpSignTitle;
    String? alpSignRange;

    final lagnaLongitude = result.lagnamResult.longitude;
    if (lagnaLongitude != null) {
      try {
        const engine = AlpLinearBoundaryTimeEngine();
        final window = engine.calculateBoundariesSync(
          birthLagnaLongitude: lagnaLongitude,
          birthDateTime: birthMoment,
          eventLocalDateTime: eventMoment,
        );

        final alpLongitude = AlpProgressionService.alpLongitudeAt(
          birthLagnaLongitude: lagnaLongitude,
          birthDateTime: birthMoment,
          moment: eventMoment,
        );
        final nakshatra = NakshatraResolver.resolve(alpLongitude);
        final rashiEnglish = ZodiacSign.names[window.rashiIndex];

        final starName = AstrologyDisplayMapper.nakshatra(
          nakshatra.name,
          isEnglish: isEnglish,
        );
        final signName = AstrologyDisplayMapper.sign(
          rashiEnglish,
          isEnglish: isEnglish,
        );

        final padaStart = _rangeFormat.format(window.startTime).toUpperCase();
        final padaEnd = _rangeFormat.format(window.endTime).toUpperCase();
        final signStart = _rangeFormat.format(window.rashiStartTime).toUpperCase();
        final signEnd = _rangeFormat.format(window.rashiEndTime).toUpperCase();

        alpPadaTitle = 'ALP lagna in $starName star, ${nakshatra.pada} pada from';
        alpPadaRange = '$padaStart to $padaEnd,';
        alpSignTitle = 'ALP lagna in $signName sign, from';
        alpSignRange = '$signStart to $signEnd';
      } catch (_) {
        // Fall back gracefully if boundaries cannot be computed
      }
    }

    return HoroscopeChartsSummaryData(
      namePrefix: namePrefix,
      clientDetails: clientDetails,
      ageLine: ageLine,
      alpPadaTitle: alpPadaTitle,
      alpPadaRange: alpPadaRange,
      alpSignTitle: alpSignTitle,
      alpSignRange: alpSignRange,
    );
  }

  /// All centered lines for callers that display raw strings.
  static List<String> lines({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) {
    final data = getData(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
    );
    return <String>[
      '${data.namePrefix}${data.clientDetails}',
      data.ageLine,
      if (data.alpPadaTitle != null) data.alpPadaTitle!,
      if (data.alpPadaRange != null) data.alpPadaRange!,
      if (data.alpSignTitle != null) data.alpSignTitle!,
      if (data.alpSignRange != null) data.alpSignRange!,
    ];
  }
}
