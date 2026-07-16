import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import 'rule_chart_support.dart';

/// Rule1 — ALP rasi adhipathi at birth position; ALP sign box marked.
abstract final class Rule1ChartDataMapper {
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
    final lordName = RasiSignLord.planetForSign(alpSignName);
    if (lordName == null) {
      return null;
    }

    final lordPosition = RuleChartSupport.birthPosition(
      result.planetResult,
      lordName,
    );

    return RuleChartSupport.build(
      rasiChart: result.rasiChart,
      centerTitle: isEnglish ? 'Rule 1' : 'Rule 1',
      alpSignName: alpSignName,
      lordName: lordName,
      planetResult: result.planetResult,
      lordPosition: lordPosition,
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
