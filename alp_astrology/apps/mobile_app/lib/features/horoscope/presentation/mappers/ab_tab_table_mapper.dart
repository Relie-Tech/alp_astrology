import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';
import 'chart_graha_table_mapper.dart';
import 'planet_details_mapper.dart';

/// Full graha table for the AB tab — same rows as Kundali + AB.
abstract final class AbTabTableMapper {
  static List<PlanetDetailRow> rows({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required AlpAbResult abResult,
  }) {
    final rows = ChartGrahaTableMapper.chartRows(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    rows.add(_abRow(abResult));
    rows.sort(_compareRows);
    return rows;
  }

  static PlanetDetailRow _abRow(AlpAbResult abResult) {
    final abNakshatra = NakshatraResolver.resolve(abResult.abLongitude);

    return PlanetDetailRow(
      planetName: 'AB',
      longitude: abResult.abLongitude,
      rasi: ZodiacSign.nameForLongitude(abResult.abLongitude),
      nakshatra: abNakshatra.name,
      pada: abNakshatra.pada,
      isRetrograde: false,
      sortOrder: -1,
    );
  }

  /// ALP first, AB second, then traditional graha order.
  static int _compareRows(PlanetDetailRow a, PlanetDetailRow b) {
    final rankA = _displayRank(a.planetName);
    final rankB = _displayRank(b.planetName);
    if (rankA != rankB) {
      return rankA.compareTo(rankB);
    }
    return a.sortOrder.compareTo(b.sortOrder);
  }

  static int _displayRank(String planetName) => switch (planetName) {
        'ALP' => -2,
        'AB' => -1,
        _ => PlanetDetailsMapper.planetOrder.indexOf(planetName).clamp(0, 99),
      };
}
