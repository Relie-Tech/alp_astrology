import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';
import 'planet_details_mapper.dart';

/// Graha table rows for the charts tab (ALP, ARP, AB rows above birth lagna, Mandi below planets).
abstract final class ChartGrahaTableMapper {
  /// Desktop / charts-tab rows with ALP, ARP, AB at event time, Lagna, planets, and Mandi.
  static List<PlanetDetailRow> chartRows({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
    double? arpLongitude,
    double? abLongitude,
    double? mandiLongitude,
  }) {
    final rows = PlanetDetailsMapper.fromHoroscopeResult(result);

    final alpRow = _alpRow(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );
    if (alpRow != null && !rows.any((r) => r.planetName == 'ALP')) {
      rows.add(alpRow);
    }

    final arpRow = _arpRow(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      arpLongitude: arpLongitude,
    );
    if (arpRow != null && !rows.any((r) => r.planetName == 'ARP')) {
      rows.add(arpRow);
    }

    final abRow = _abRow(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      abLongitude: abLongitude,
    );
    if (abRow != null && !rows.any((r) => r.planetName == 'AB')) {
      rows.add(abRow);
    }

    final resolvedMandi = mandiLongitude ?? result.mandiLongitude;
    if (resolvedMandi != null &&
        !rows.any((r) => r.planetName == 'Mandi' || r.planetName == 'Maandhi')) {
      final mandiRow = _mandiRow(result: result, mandiLongitude: resolvedMandi);
      if (mandiRow != null) {
        rows.add(mandiRow);
      }
    }

    rows.sort(_compareRows);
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
      sortOrder: -3,
    );
  }

  static PlanetDetailRow? _arpRow({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? arpLongitude,
  }) {
    double? longitude = arpLongitude;
    if (longitude == null) {
      if (birthDetails == null || eventMoment == null) {
        return null;
      }
      final moonPos = result.planetResult.positions
          .where((p) => p.planetName == 'Moon')
          .firstOrNull;
      final moonLongitude = moonPos?.longitude;
      if (moonLongitude == null) {
        return null;
      }
      final arpResult = const AlpArpEngine().calculate(
        birthMoonLongitude: moonLongitude,
        birthDateTime: birthDetails.dateTimeOfBirth,
        eventLocalDateTime: eventMoment,
      );
      longitude = arpResult.arpLongitude;
    }

    var value = longitude % 360;
    if (value < 0) {
      value += 360;
    }
    final nakshatra = NakshatraResolver.resolve(value);

    return PlanetDetailRow(
      planetName: 'ARP',
      longitude: value,
      rasi: ZodiacSign.nameForLongitude(value),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: -2,
    );
  }

  static PlanetDetailRow? _abRow({
    required HoroscopeResult result,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? abLongitude,
  }) {
    double? longitude = abLongitude;
    if (longitude == null) {
      final birthLagnaLongitude = result.lagnamResult.longitude;
      if (birthLagnaLongitude == null ||
          birthDetails == null ||
          eventMoment == null) {
        return null;
      }
      final alpWindow = const AlpLinearBoundaryTimeEngine().calculateBoundariesSync(
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birthDetails.dateTimeOfBirth,
        eventLocalDateTime: eventMoment,
      );
      final abResult = const AlpAbEngine().calculate(
        alpWindow: alpWindow,
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birthDetails.dateTimeOfBirth,
        eventLocalDateTime: eventMoment,
      );
      longitude = abResult.abLongitude;
    }

    var value = longitude % 360;
    if (value < 0) {
      value += 360;
    }
    final nakshatra = NakshatraResolver.resolve(value);

    return PlanetDetailRow(
      planetName: 'AB',
      longitude: value,
      rasi: ZodiacSign.nameForLongitude(value),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: -1,
    );
  }

  static PlanetDetailRow? _mandiRow({
    required HoroscopeResult result,
    double? mandiLongitude,
  }) {
    final longitude = mandiLongitude ?? result.mandiLongitude;
    if (longitude == null) {
      return null;
    }

    var value = longitude % 360;
    if (value < 0) {
      value += 360;
    }
    final nakshatra = NakshatraResolver.resolve(value);

    return PlanetDetailRow(
      planetName: 'Mandi',
      longitude: value,
      rasi: ZodiacSign.nameForLongitude(value),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: 10,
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
        'ALP' => -3,
        'ARP' => -2,
        'AB' => -1,
        'Lagna' => 0,
        'Sun' => 1,
        'Moon' => 2,
        'Mars' => 3,
        'Mercury' => 4,
        'Jupiter' => 5,
        'Venus' => 6,
        'Saturn' => 7,
        'Rahu' => 8,
        'Ketu' => 9,
        'Mandi' || 'Maandhi' => 10,
        _ => PlanetDetailsMapper.planetOrder.indexOf(planetName).clamp(0, 99),
      };
}
