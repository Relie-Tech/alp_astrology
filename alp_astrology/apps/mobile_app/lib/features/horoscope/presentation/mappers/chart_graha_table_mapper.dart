import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';
import 'planet_details_mapper.dart';

/// Graha table rows for the charts tab (ALP row above birth lagna).
abstract final class ChartGrahaTableMapper {
  /// Desktop / charts-tab rows with optional ALP lagna at event time.
  static List<PlanetDetailRow> chartRows({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
  }) {
    final rows = PlanetDetailsMapper.fromHoroscopeResult(result);

    final alpRow = _alpRow(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );
    if (alpRow != null) {
      rows.add(alpRow);
      rows.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    return rows;
  }

  static List<PlanetDetailRow> desktopRows(HoroscopeResult result) {
    return chartRows(result: result);
  }

  static PlanetDetailRow? _alpRow({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
  }) {
    final birthLagnaLongitude = result.lagnamResult.longitude;
    if (birthLagnaLongitude == null ||
        birthDetails == null ||
        eventMoment == null) {
      return null;
    }

    final alpLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
    final nakshatra = NakshatraResolver.resolve(alpLongitude);

    return PlanetDetailRow(
      planetName: 'ALP',
      longitude: alpLongitude,
      rasi: ZodiacSign.nameForLongitude(alpLongitude),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: -1,
    );
  }
}
