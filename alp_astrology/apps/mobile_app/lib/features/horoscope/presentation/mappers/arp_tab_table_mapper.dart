import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';
import 'chart_graha_table_mapper.dart';
import 'planet_details_mapper.dart';

/// Full graha table for the ARP tab — same rows as Kundali + ARP.
abstract final class ArpTabTableMapper {
  static List<PlanetDetailRow> rows({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required AlpArpResult arpResult,
  }) {
    final rows = ChartGrahaTableMapper.chartRows(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    rows.add(_arpRow(arpResult));
    rows.sort(_compareRows);
    return rows;
  }

  static PlanetDetailRow _arpRow(AlpArpResult arpResult) {
    final nakshatra = NakshatraResolver.resolve(arpResult.arpLongitude);

    return PlanetDetailRow(
      planetName: 'ARP',
      longitude: arpResult.arpLongitude,
      rasi: ZodiacSign.nameForLongitude(arpResult.arpLongitude),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: -1,
    );
  }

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
        'ARP' => -1,
        _ => PlanetDetailsMapper.planetOrder.indexOf(planetName).clamp(0, 99),
      };
}
