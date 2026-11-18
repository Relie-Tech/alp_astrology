import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/lagnam_calculation_result.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/utils/nakshatra.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/planet_detail_row.dart';

/// Maps [HoroscopeResult] into sorted planet detail rows.
class PlanetDetailsMapper {
  const PlanetDetailsMapper._();

  /// Traditional graha display order (Lagna first).
  static const List<String> planetOrder = <String>[
    'Lagna',
    'Sun',
    'Moon',
    'Mars',
    'Mercury',
    'Jupiter',
    'Venus',
    'Saturn',
    'Rahu',
    'Ketu',
    'Mandi',
  ];

  /// Builds planet rows from [result], sorted by [planetOrder].
  static List<PlanetDetailRow> fromHoroscopeResult(HoroscopeResult result) {
    final rows = <PlanetDetailRow>[
      _fromLagna(result.lagnamResult),
      for (final planet in result.planetResult.positions) _fromPlanet(planet),
      if (result.mandiLongitude != null) _fromMandi(result.mandiLongitude!),
    ];

    rows.sort(
      (a, b) => a.sortOrder.compareTo(b.sortOrder),
    );

    return rows;
  }

  static PlanetDetailRow _fromLagna(LagnamCalculationResult lagnam) {
    final longitude = lagnam.longitude;
    final nakshatra = longitude == null
        ? null
        : Nakshatra.resolveFromMoonLongitude(longitude);

    return PlanetDetailRow(
      planetName: 'Lagna',
      longitude: longitude,
      rasi: lagnam.signName,
      nakshatra: nakshatra?.name ?? '—',
      pada: nakshatra?.pada,
      isRetrograde: false,
      sortOrder: _sortIndex('Lagna'),
    );
  }

  static PlanetDetailRow _fromPlanet(PlanetPosition planet) {
    final longitude = planet.longitude;
    final nakshatra = longitude == null
        ? null
        : Nakshatra.resolveFromMoonLongitude(longitude);

    final isNode = planet.planetName == 'Rahu' || planet.planetName == 'Ketu';
    return PlanetDetailRow(
      planetName: planet.planetName,
      longitude: longitude,
      rasi: planet.signName,
      nakshatra: nakshatra?.name ?? '—',
      pada: nakshatra?.pada,
      isRetrograde: planet.isRetrograde && !isNode,
      sortOrder: _sortIndex(planet.planetName),
    );
  }

  static PlanetDetailRow _fromMandi(double longitude) {
    final nakshatra = Nakshatra.resolveFromMoonLongitude(longitude);
    return PlanetDetailRow(
      planetName: 'Mandi',
      longitude: longitude,
      rasi: ZodiacSign.nameForLongitude(longitude),
      nakshatra: nakshatra.name,
      pada: nakshatra.pada,
      isRetrograde: false,
      sortOrder: _sortIndex('Mandi'),
    );
  }

  static int _sortIndex(String planetName) {
    final index = planetOrder.indexOf(planetName);
    return index < 0 ? planetOrder.length : index;
  }
}
