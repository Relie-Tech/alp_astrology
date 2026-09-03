import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';
import 'planet_details_mapper.dart';

/// Graha table rows for the charts tab (ALP row above birth lagna).
abstract final class ChartGrahaTableMapper {
  /// Desktop / charts-tab rows with optional ALP lagna at event time.
  ///
  /// When [alpLongitude] is set, that longitude is used for the ALP row
  /// (e.g. Prasannam: current lagna + N×3°).
  static List<PlanetDetailRow> chartRows({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
  }) {
    final rows = PlanetDetailsMapper.fromHoroscopeResult(result);

    final alpRow = _alpRow(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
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
    double? alpLongitude,
  }) {
    double? longitude = alpLongitude;
    if (longitude == null) {
      final birthLagnaLongitude = result.lagnamResult.longitude;
      if (birthLagnaLongitude == null ||
          birthDetails == null ||
          eventMoment == null) {
        return null;
      }
      longitude = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birthDetails.dateTimeOfBirth,
        moment: eventMoment,
      );
    }

    var value = longitude % 360;
    if (value < 0) {
      value += 360;
    }
    final nakshatra = NakshatraResolver.resolve(value);

    return PlanetDetailRow(
      planetName: 'ALP',
      longitude: value,
      rasi: ZodiacSign.nameForLongitude(value),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: -1,
    );
  }
}
