import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/nakshatra_lord.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import 'rule_chart_support.dart';

/// Rule3 — ALP rasi + nakshatra adhipathis at birth positions only.
abstract final class Rule3ChartDataMapper {
  static ChartData? fromHoroscopeResult({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) {
    final alpLongitude = _alpLongitude(result, birthDetails, eventMoment);
    if (alpLongitude == null) {
      return null;
    }

    final alpSignName = ZodiacSign.nameForLongitude(alpLongitude);
    final rasiLordName = RasiSignLord.planetForSign(alpSignName);
    if (rasiLordName == null) {
      return null;
    }

    final nakshatraLordName = NakshatraLord.planetAtLongitude(alpLongitude);
    final lordPositions = RuleChartSupport.lordPositionsAtBirth(
      planetResult: result.planetResult,
      lordNames: [rasiLordName, nakshatraLordName],
    );

    return RuleChartSupport.buildWithLordPositions(
      rasiChart: result.rasiChart,
      centerTitle: isEnglish ? 'Rule 3' : 'Rule 3',
      alpSignName: alpSignName,
      lordPositions: lordPositions,
    );
  }

  static double? _alpLongitude(
    HoroscopeResult result,
    BirthDetails birthDetails,
    DateTime eventMoment,
  ) {
    final birthLagnaLongitude = result.lagnamResult.longitude;
    if (birthLagnaLongitude == null) {
      return null;
    }

    return AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
  }
}
