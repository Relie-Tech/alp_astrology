import 'package:alp_engine/alp_engine.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/lagnam_calculation_result.dart';
import '../../engine/models/navamsa_chart.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/models/rasi_chart.dart';
import '../../engine/models/rasi_house.dart';
import '../../engine/utils/navamsa.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';
import '../models/chart_planet.dart';
import 'tithi_soonya_rasi.dart';

/// Maps [HoroscopeResult] chart outputs to [ChartData].
class ChartDataMapper {
  const ChartDataMapper._();

  static const Map<String, ({int row, int col})> _southIndianGrid = {
    'Meena': (row: 0, col: 0),
    'Mesha': (row: 0, col: 1),
    'Vrishabha': (row: 0, col: 2),
    'Mithuna': (row: 0, col: 3),
    'Kumbha': (row: 1, col: 0),
    'Karka': (row: 1, col: 3),
    'Makara': (row: 2, col: 0),
    'Simha': (row: 2, col: 3),
    'Dhanu': (row: 3, col: 0),
    'Vrischika': (row: 3, col: 1),
    'Tula': (row: 3, col: 2),
    'Kanya': (row: 3, col: 3),
  };

  static const Map<String, ({String en, String ta})> _abbreviations = {
    'Sun': (en: 'Su', ta: 'சூ'),
    'Moon': (en: 'Mo', ta: 'சந்'),
    'Mars': (en: 'Ma', ta: 'செவ்'),
    'Mercury': (en: 'Me', ta: 'புத'),
    'Jupiter': (en: 'Ju', ta: 'குரு'),
    'Venus': (en: 'Ve', ta: 'சுக்'),
    'Saturn': (en: 'Sa', ta: 'சனி'),
    'Rahu': (en: 'Ra', ta: 'ராகு'),
    'Ketu': (en: 'Ke', ta: 'கேது'),
    'Lagna': (en: 'Lag', ta: 'லக்'),
    'ALP': (en: 'ALP', ta: 'ALP'),
  };

  /// Builds rasi [ChartData] from [HoroscopeResult].
  ///
  /// When [alpLongitude] is set, ALP is placed at that sidereal longitude
  /// (instead of birth→event ALP progression).
  static ChartData fromHoroscopeResult(
    HoroscopeResult result, {
    required ChartType type,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
    String? centerTitle,
    bool showSoonya = true,
  }) {
    switch (type) {
      case ChartType.rasi:
        return fromRasiChart(
          result.rasiChart,
          lagnam: result.lagnamResult,
          planets: result.planetResult,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          alpLongitude: alpLongitude,
          centerTitle: centerTitle,
          // ALP's Navamsa (D9) sign — e.g. Punarpoosam 3 → Mithuna.
          d9SignName: _alpSignForChart(
            type: ChartType.navamsa,
            lagnam: result.lagnamResult,
            birthDetails: birthDetails,
            eventMoment: eventMoment,
            alpLongitude: alpLongitude,
          ),
          soonyaSignNames:
              showSoonya ? _soonyaSignNames(result) : const <String>{},
        );
      case ChartType.navamsa:
        return fromNavamsaChart(
          result.navamsaChart,
          lagnam: result.lagnamResult,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          alpLongitude: alpLongitude,
          centerTitle: centerTitle,
        );
    }
  }

  /// Builds [ChartData] from a [RasiChart].
  static ChartData fromRasiChart(
    RasiChart chart, {
    LagnamCalculationResult? lagnam,
    PlanetPositionCalculationResult? planets,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
    String? centerTitle,
    String? d9SignName,
    Set<String> soonyaSignNames = const <String>{},
  }) {
    return _fromHouses(
      type: ChartType.rasi,
      centerTitle: centerTitle ?? 'Rasi Chart',
      houses: chart.houses,
      lagnam: lagnam,
      planets: planets,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
      highlightBlueSignName: d9SignName,
      highlightSoonyaSignNames: soonyaSignNames,
    );
  }

  /// Builds [ChartData] from a [NavamsaChart].
  static ChartData fromNavamsaChart(
    NavamsaChart chart, {
    LagnamCalculationResult? lagnam,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
    String? centerTitle,
  }) {
    return _fromHouses(
      type: ChartType.navamsa,
      centerTitle: centerTitle ?? 'Navamsa Chart',
      houses: chart.houses,
      lagnam: lagnam,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );
  }

  static ChartData _fromHouses({
    required ChartType type,
    required String centerTitle,
    required List<RasiHouse> houses,
    LagnamCalculationResult? lagnam,
    PlanetPositionCalculationResult? planets,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
    String? highlightBlueSignName,
    Set<String> highlightSoonyaSignNames = const <String>{},
  }) {
    final chartHouses = <ChartHouse>[];
    final degreesByPlanet = _degreesByPlanet(
      type: type,
      lagnam: lagnam,
      planets: planets,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );
    final alpSignName = _alpSignForChart(
      type: type,
      lagnam: lagnam,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );

    for (final house in houses) {
      final grid = _southIndianGrid[house.signName];
      if (grid == null) {
        continue;
      }

      final occupants = List<String>.from(house.occupants);
      if (alpSignName == house.signName && !occupants.contains('ALP')) {
        occupants.add('ALP');
      }

      final planetsInHouse = <ChartPlanet>[
        for (final occupant in occupants)
          _planetFromOccupant(
            occupant,
            degreesByPlanet,
            signName: house.signName,
          ),
      ];

      chartHouses.add(
        ChartHouse(
          signNumber: ZodiacSign.indexForName(house.signName) + 1,
          signName: house.signName,
          gridRow: grid.row,
          gridCol: grid.col,
          planets: planetsInHouse,
          isLagnaHouse: house.hasLagna,
          highlightBlue: highlightBlueSignName != null &&
              house.signName == highlightBlueSignName,
          highlightSoonya: highlightSoonyaSignNames.contains(house.signName),
        ),
      );
    }

    return ChartData(
      type: type,
      centerTitle: centerTitle,
      houses: chartHouses,
    );
  }

  static Set<String> _soonyaSignNames(HoroscopeResult result) {
    double? sunLongitude;
    double? moonLongitude;
    for (final position in result.planetResult.positions) {
      if (position.planetName == 'Sun') {
        sunLongitude = position.longitude;
      } else if (position.planetName == 'Moon') {
        moonLongitude = position.longitude;
      }
    }
    if (sunLongitude == null || moonLongitude == null) {
      return const <String>{};
    }
    // Uses Moon−Sun 12° tithi window (start/end elongation), then Drik Ganit
    // soonya pairs for that tithi.
    return TithiSoonyaRasi.signsForLongitudes(
      sunLongitude: sunLongitude,
      moonLongitude: moonLongitude,
    );
  }

  static Map<String, double?> _degreesByPlanet({
    required ChartType type,
    LagnamCalculationResult? lagnam,
    PlanetPositionCalculationResult? planets,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
  }) {
    final degrees = <String, double?>{};
    if (lagnam?.degree != null) {
      degrees['Lagna'] = lagnam!.degree;
    }
    if (planets != null) {
      for (final planet in planets.positions) {
        degrees[planet.planetName] = planet.degree;
      }
    }
    if (type == ChartType.rasi) {
      final alpDegree = _alpDegreeInSign(
        lagnam: lagnam,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        alpLongitude: alpLongitude,
      );
      if (alpDegree != null) {
        degrees['ALP'] = alpDegree;
      }
    }
    return degrees;
  }

  static String? _alpSignForChart({
    required ChartType type,
    LagnamCalculationResult? lagnam,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
  }) {
    final longitude = _alpLongitude(
      lagnam: lagnam,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );
    if (longitude == null) {
      return null;
    }
    if (type == ChartType.navamsa) {
      return Navamsa.resolveFromLongitude(longitude).signName;
    }
    return ZodiacSign.nameForLongitude(longitude);
  }

  static double? _alpDegreeInSign({
    LagnamCalculationResult? lagnam,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
  }) {
    final longitude = _alpLongitude(
      lagnam: lagnam,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
    );
    if (longitude == null) {
      return null;
    }
    return ZodiacSign.degreeInSign(longitude);
  }

  static double? _alpLongitude({
    LagnamCalculationResult? lagnam,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
    double? alpLongitude,
  }) {
    if (alpLongitude != null) {
      var value = alpLongitude % 360;
      if (value < 0) {
        value += 360;
      }
      return value;
    }

    final birthLagnaLongitude = lagnam?.longitude;
    if (birthLagnaLongitude == null ||
        birthDetails == null ||
        eventMoment == null) {
      return null;
    }

    return AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
  }

  static ChartPlanet _planetFromOccupant(
    String occupant,
    Map<String, double?> degreesByPlanet, {
    String? signName,
  }) {
    final isRetrograde = occupant.contains('(R)');
    final normalized = occupant.replaceAll(' (R)', '').trim();
    final abbrev = _abbreviations[normalized] ?? (en: normalized, ta: normalized);

    return ChartPlanet(
      name: normalized,
      englishAbbreviation: abbrev.en,
      tamilAbbreviation: abbrev.ta,
      isRetrograde: isRetrograde,
      isLagna: normalized == 'Lagna',
      degreeInSign: degreesByPlanet[normalized],
      signName: signName,
    );
  }
}
