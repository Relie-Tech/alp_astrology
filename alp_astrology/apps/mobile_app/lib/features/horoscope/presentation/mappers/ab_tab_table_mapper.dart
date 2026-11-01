import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../models/planet_detail_row.dart';
import 'chart_graha_table_mapper.dart';

/// Full graha table for the AB tab — same rows as Kundali + AB.
abstract final class AbTabTableMapper {
  static List<PlanetDetailRow> rows({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required AlpAbResult abResult,
  }) {
    return ChartGrahaTableMapper.chartRows(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      abLongitude: abResult.abLongitude,
    );
  }
}
