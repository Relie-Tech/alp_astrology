import 'package:alp_engine/alp_engine.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/gochara_analysis.dart';
import '../../domain/entities/horoscope_result.dart';
import '../models/engine_calculation_request.dart';
import '../models/horoscope_calculation_output.dart';
import '../pipeline/horoscope_calculation_pipeline.dart';
import '../utils/nakshatra.dart';
import '../../presentation/mappers/alp_dasha_display_mapper.dart';
import '../../presentation/mappers/chart_meta_footer_mapper.dart';
import '../../presentation/models/chart_data.dart';
import '../../presentation/models/chart_house.dart';
import '../../presentation/models/chart_planet.dart';

/// Calculation engine for Gocharam (Transit) analysis and Dual Rashi chart plotting.
class GocharaCalculatorService {
  const GocharaCalculatorService();

  static const List<String> _canonicalPlanets = <String>[
    'Sun',
    'Moon',
    'Mars',
    'Mercury',
    'Jupiter',
    'Venus',
    'Saturn',
    'Rahu',
    'Ketu',
  ];

  static const Map<String, String> _planetTamilShort = <String, String>{
    'Sun': 'சூரி',
    'Moon': 'சந்',
    'Mars': 'செவ்',
    'Mercury': 'புத',
    'Jupiter': 'குரு',
    'Venus': 'சுக்',
    'Saturn': 'சனி',
    'Rahu': 'ராகு',
    'Ketu': 'கேது',
  };

  static const Map<String, String> _planetEnglishShort = <String, String>{
    'Sun': 'Sun',
    'Moon': 'Moon',
    'Mars': 'Mars',
    'Mercury': 'Merc',
    'Jupiter': 'Jup',
    'Venus': 'Ven',
    'Saturn': 'Sat',
    'Rahu': 'Rahu',
    'Ketu': 'Ketu',
  };

  static const List<({int signNumber, String name, int row, int col})> _signLayout = [
    (signNumber: 1, name: 'Mesha', row: 0, col: 1),
    (signNumber: 2, name: 'Vrishabha', row: 0, col: 2),
    (signNumber: 3, name: 'Mithuna', row: 0, col: 3),
    (signNumber: 4, name: 'Karka', row: 1, col: 3),
    (signNumber: 5, name: 'Simha', row: 2, col: 3),
    (signNumber: 6, name: 'Kanya', row: 3, col: 3),
    (signNumber: 7, name: 'Tula', row: 3, col: 2),
    (signNumber: 8, name: 'Vrischika', row: 3, col: 1),
    (signNumber: 9, name: 'Dhanu', row: 3, col: 0),
    (signNumber: 10, name: 'Makara', row: 2, col: 0),
    (signNumber: 11, name: 'Kumbha', row: 1, col: 0),
    (signNumber: 12, name: 'Meena', row: 0, col: 0),
  ];

  /// Standard Gochara Vedha pairs (Benefic house -> Obstructing house) from Janma Rasi.
  static const Map<String, Map<int, int>> _vedhaRules = {
    'Sun': {3: 9, 6: 12, 10: 4, 11: 5},
    'Moon': {1: 5, 3: 9, 6: 12, 7: 2, 10: 4, 11: 8},
    'Mars': {3: 12, 6: 9, 11: 5},
    'Mercury': {2: 5, 4: 3, 6: 9, 8: 1, 10: 8, 11: 12},
    'Jupiter': {2: 12, 5: 4, 7: 3, 9: 10, 11: 8},
    'Venus': {1: 8, 2: 7, 3: 1, 4: 10, 5: 9, 8: 5, 9: 11, 11: 3, 12: 6},
    'Saturn': {3: 12, 6: 9, 11: 5},
    'Rahu': {3: 12, 6: 9, 11: 5},
    'Ketu': {3: 12, 6: 9, 11: 5},
  };

  /// Computes the complete Gocharam analysis comparing natal vs transit.
  Future<GocharaAnalysis> calculate({
    required HoroscopeResult natalResult,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) async {
    // 1. Calculate transit planetary positions for the event moment at native's location.
    final transitRequest = EngineCalculationRequest(
      clientId: '${birthDetails.clientId}_transit',
      clientName: birthDetails.name,
      dateOfBirth: eventMoment,
      timeOfBirth: eventMoment,
      birthPlace: birthDetails.city,
      country: birthDetails.country,
      state: birthDetails.state,
      city: birthDetails.city,
      latitude: birthDetails.latitude,
      longitude: birthDetails.longitude,
      timezone: birthDetails.timezone,
    );

    final pipeline = HoroscopeCalculationPipeline.production();
    final transitOutput = await pipeline.execute(transitRequest);

    // 2. Identify Natal Moon and Janma Nakshatra index.
    final natalMoon = natalResult.planetResult.positions.firstWhere(
      (p) => p.planetName == 'Moon',
      orElse: () => natalResult.planetResult.positions.first,
    );
    final natalMoonLong = natalMoon.longitude ?? 0.0;
    final natalMoonSign = (natalMoonLong / 30.0).floor() + 1;
    final natalMoonNak = Nakshatra.resolveFromMoonLongitude(natalMoonLong);
    final birthStarIndex = _nakshatraIndex(natalMoonNak.name);

    // 3. Transit Moon for Murthi Nirnaya.
    final transitMoon = transitOutput.planets.positions.firstWhere(
      (p) => p.planetName == 'Moon',
      orElse: () => transitOutput.planets.positions.first,
    );
    final transitMoonLong = transitMoon.longitude ?? 0.0;
    final transitMoonSign = (transitMoonLong / 30.0).floor() + 1;
    final moonSignDiffFromNatal =
        ((transitMoonSign - natalMoonSign + 12) % 12) + 1;
    final activeMurthi = _resolveMurthi(moonSignDiffFromNatal);

    // 4. Transit Sun for combustion determination.
    final transitSun = transitOutput.planets.positions.firstWhere(
      (p) => p.planetName == 'Sun',
      orElse: () => transitOutput.planets.positions.first,
    );
    final transitSunLong = transitSun.longitude ?? 0.0;

    // Map all transit planets to signs for Vedha checks.
    final transitPlanetSignMap = <String, int>{};
    for (final p in transitOutput.planets.positions) {
      transitPlanetSignMap[p.planetName] =
          ((p.longitude ?? 0.0) / 30.0).floor() + 1;
    }

    // 5. Analyze each planet.
    final planetAnalyses = <GocharaPlanetAnalysis>[];
    for (final planetName in _canonicalPlanets) {
      final transitPlanet = transitOutput.planets.positions.firstWhere(
        (p) => p.planetName == planetName,
        orElse: () => transitOutput.planets.positions.first,
      );
      final tLong = transitPlanet.longitude ?? 0.0;
      final tNak = Nakshatra.resolveFromMoonLongitude(tLong);
      final tNakName = tNak.name;
      final tPada = tNak.pada;

      final natalPlanet = natalResult.planetResult.positions.firstWhere(
        (p) => p.planetName == planetName,
        orElse: () => natalResult.planetResult.positions.first,
      );
      final nLong = natalPlanet.longitude ?? 0.0;
      final nNak = Nakshatra.resolveFromMoonLongitude(nLong);
      final nNakName = nNak.name;
      final nPada = nNak.pada;

      final transitStarIdx = _nakshatraIndex(tNakName);
      final starCount =
          ((transitStarIdx - birthStarIndex + 27) % 27) + 1; // 1 to 27
      final taraIdx = (starCount - 1) % 9;
      final tara = TaraBalam.values[taraIdx];

      // Combustion check
      final isCombust = _checkCombustion(
        planetName: planetName,
        planetLongitude: tLong,
        sunLongitude: transitSunLong,
        isRetrograde: transitPlanet.isRetrograde,
      );

      // Vedha check
      final transitSign = (tLong / 30.0).floor() + 1;
      final transitHouseFromMoon =
          ((transitSign - natalMoonSign + 12) % 12) + 1;
      final vedhaResult = _checkVedha(
        planetName: planetName,
        houseFromMoon: transitHouseFromMoon,
        natalMoonSign: natalMoonSign,
        transitPlanetSignMap: transitPlanetSignMap,
        isEnglish: isEnglish,
      );

      // Latta check
      final hasLatta = _checkLatta(
        planetName: planetName,
        planetStarIndex: transitStarIdx,
        birthStarIndex: birthStarIndex,
      );

      planetAnalyses.add(
        GocharaPlanetAnalysis(
          name: planetName,
          tamilName: _planetTamilShort[planetName] ?? planetName,
          natalLongitude: natalPlanet.longitude,
          natalRasiName: natalPlanet.signName,
          natalNakshatra: nNakName,
          natalPada: nPada,
          transitLongitude: tLong,
          transitRasiName: transitPlanet.signName,
          transitNakshatra: tNakName,
          transitPada: tPada,
          starFromBirthStar: starCount,
          tara: tara,
          murthi: activeMurthi,
          vedha: vedhaResult.vedha,
          vipareetaVedha: vedhaResult.vipareetaVedha,
          hasLatta: hasLatta,
          isRetrograde: transitPlanet.isRetrograde,
          isCombust: isCombust,
        ),
      );
    }

    // 6. ALP Lord Path & Dasha Lord Path
    final birthLagnaLong = natalResult.lagnamResult.longitude ?? 0.0;
    const boundaryEngine = AlpLinearBoundaryTimeEngine();
    final alpWindow = boundaryEngine.calculateBoundariesSync(
      birthLagnaLongitude: birthLagnaLong,
      birthDateTime: birthDetails.dateTimeOfBirth,
      eventLocalDateTime: eventMoment,
    );
    final alpLordPath = AlpDashaDisplayMapper.pathValue(
      window: alpWindow,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
    );

    final dashaLordPath = ChartMetaFooterMapper.vimshottariDashaPathValue(
          result: natalResult,
          isEnglish: isEnglish,
        ) ??
        '—';

    // 7. Dual Rashi Chart
    final dualChart = _generateDualChart(
      natalResult: natalResult,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      transitOutput: transitOutput,
      planetAnalyses: planetAnalyses,
      isEnglish: isEnglish,
    );

    final nLagnaNak = Nakshatra.resolveFromMoonLongitude(birthLagnaLong);
    final tLagnaLong = transitOutput.lagnam.longitude ?? 0.0;
    final tLagnaNak = Nakshatra.resolveFromMoonLongitude(tLagnaLong);

    return GocharaAnalysis(
      eventMoment: eventMoment,
      alpLordPath: alpLordPath,
      dashaLordPath: dashaLordPath,
      natalLagnamLongitude: natalResult.lagnamResult.longitude,
      natalLagnamRasi: natalResult.lagnamResult.signName,
      natalLagnamNakshatra: nLagnaNak.name,
      natalLagnamPada: nLagnaNak.pada,
      transitLagnamLongitude: tLagnaLong,
      transitLagnamRasi: transitOutput.lagnam.signName,
      transitLagnamNakshatra: tLagnaNak.name,
      transitLagnamPada: tLagnaNak.pada,
      planets: planetAnalyses,
      dualChartData: dualChart,
    );
  }

  static int _nakshatraIndex(String name) {
    final idx = Nakshatra.names.indexWhere(
      (n) => n.toLowerCase() == name.toLowerCase(),
    );
    return idx >= 0 ? idx : 0;
  }

  static MurthiNirnaya _resolveMurthi(int signDiffFromMoon) {
    switch (signDiffFromMoon) {
      case 1:
      case 6:
      case 11:
        return MurthiNirnaya.swarna;
      case 2:
      case 5:
      case 9:
        return MurthiNirnaya.rajatha;
      case 3:
      case 7:
      case 10:
        return MurthiNirnaya.thamra;
      case 4:
      case 8:
      case 12:
      default:
        return MurthiNirnaya.loha;
    }
  }

  static bool _checkCombustion({
    required String planetName,
    required double planetLongitude,
    required double sunLongitude,
    required bool isRetrograde,
  }) {
    if (planetName == 'Sun' || planetName == 'Rahu' || planetName == 'Ketu') {
      return false;
    }
    var diff = (planetLongitude - sunLongitude).abs();
    if (diff > 180) diff = 360 - diff;

    switch (planetName) {
      case 'Moon':
        return diff <= 12.0;
      case 'Mars':
        return diff <= 17.0;
      case 'Mercury':
        return isRetrograde ? diff <= 12.0 : diff <= 14.0;
      case 'Jupiter':
        return diff <= 11.0;
      case 'Venus':
        return isRetrograde ? diff <= 8.0 : diff <= 10.0;
      case 'Saturn':
        return diff <= 15.0;
      default:
        return false;
    }
  }

  static ({String vedha, String vipareetaVedha}) _checkVedha({
    required String planetName,
    required int houseFromMoon,
    required int natalMoonSign,
    required Map<String, int> transitPlanetSignMap,
    required bool isEnglish,
  }) {
    final rules = _vedhaRules[planetName];
    if (rules == null || !rules.containsKey(houseFromMoon)) {
      return (vedha: '-', vipareetaVedha: '-');
    }

    final vedhaHouse = rules[houseFromMoon]!;
    final actualVedhaSign = ((natalMoonSign - 1 + (vedhaHouse - 1)) % 12) + 1;

    // Check if any transit planet is sitting in actualVedhaSign (excluding exemptions).
    for (final entry in transitPlanetSignMap.entries) {
      final otherPlanet = entry.key;
      final otherSign = entry.value;

      if (otherSign == actualVedhaSign && otherPlanet != planetName) {
        // Exemptions: Sun & Saturn (father & son), Moon & Mercury (mother & son)
        if ((planetName == 'Sun' && otherPlanet == 'Saturn') ||
            (planetName == 'Saturn' && otherPlanet == 'Sun')) {
          continue;
        }
        if ((planetName == 'Moon' && otherPlanet == 'Mercury') ||
            (planetName == 'Mercury' && otherPlanet == 'Moon')) {
          continue;
        }
        final label = isEnglish
            ? (_planetEnglishShort[otherPlanet] ?? otherPlanet)
            : (_planetTamilShort[otherPlanet] ?? otherPlanet);
        return (vedha: label, vipareetaVedha: '-');
      }
    }

    return (vedha: '-', vipareetaVedha: '-');
  }

  static bool _checkLatta({
    required String planetName,
    required int planetStarIndex,
    required int birthStarIndex,
  }) {
    int? kickTarget;
    switch (planetName) {
      case 'Sun':
        kickTarget = (planetStarIndex + 12 - 1) % 27;
        break;
      case 'Mars':
        kickTarget = (planetStarIndex + 3 - 1) % 27;
        break;
      case 'Jupiter':
        kickTarget = (planetStarIndex + 6 - 1) % 27;
        break;
      case 'Saturn':
        kickTarget = (planetStarIndex + 8 - 1) % 27;
        break;
      case 'Moon':
        kickTarget = (planetStarIndex - 22 + 1 + 54) % 27;
        break;
      case 'Mercury':
        kickTarget = (planetStarIndex - 7 + 1 + 54) % 27;
        break;
      case 'Venus':
        kickTarget = (planetStarIndex - 5 + 1 + 54) % 27;
        break;
      case 'Rahu':
      case 'Ketu':
        kickTarget = (planetStarIndex - 9 + 1 + 54) % 27;
        break;
    }

    return kickTarget == birthStarIndex;
  }

  /// Builds the Dual V1 Rashi Chart combining Natal and Transit grahas.
  static ChartData _generateDualChart({
    required HoroscopeResult natalResult,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required HoroscopeCalculationOutput transitOutput,
    required List<GocharaPlanetAnalysis> planetAnalyses,
    required bool isEnglish,
  }) {
    final natalLagnaLong = natalResult.lagnamResult.longitude ?? 0.0;
    final natalLagnaSign = (natalLagnaLong / 30.0).floor() + 1;

    final alpLong = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: natalLagnaLong,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
    final alpSign = (alpLong / 30.0).floor() + 1;

    final houses = <ChartHouse>[];

    for (final sign in _signLayout) {
      final signNum = sign.signNumber;
      final chartPlanets = <ChartPlanet>[];

      // 1. Natal Lagna marker
      final isNatalLagna = signNum == natalLagnaSign;
      if (isNatalLagna) {
        chartPlanets.add(
          ChartPlanet(
            name: 'Lagna',
            englishAbbreviation: 'Lag',
            tamilAbbreviation: 'லக்',
            isLagna: true,
            degreeInSign: natalLagnaLong % 30.0,
          ),
        );
      }

      // 2. ALP Marker
      if (signNum == alpSign) {
        chartPlanets.add(
          ChartPlanet(
            name: 'ALP',
            englishAbbreviation: 'ALP',
            tamilAbbreviation: 'ALP',
            degreeInSign: alpLong % 30.0,
          ),
        );
      }

      // 3. Natal Planets in this sign
      for (final p in natalResult.planetResult.positions) {
        final pLong = p.longitude ?? 0.0;
        final pSign = (pLong / 30.0).floor() + 1;
        if (pSign == signNum) {
          final tamilShort = _planetTamilShort[p.planetName] ?? p.planetName;
          final engShort = _planetEnglishShort[p.planetName] ?? p.planetName;
          chartPlanets.add(
            ChartPlanet(
              name: p.planetName,
              englishAbbreviation: engShort,
              tamilAbbreviation: tamilShort,
              isRetrograde: p.isRetrograde,
              degreeInSign: pLong % 30.0,
              textRed: false,
              signName: p.signName,
            ),
          );
        }
      }

      // 4. Transit Planets in this sign (shown in parentheses with red text)
      for (final analysis in planetAnalyses) {
        final tSign = (analysis.transitLongitude / 30.0).floor() + 1;
        if (tSign == signNum) {
          var tLabelTamil = '(${analysis.tamilName}';
          var tLabelEng =
              '(${_planetEnglishShort[analysis.name] ?? analysis.name}';

          if (analysis.isCombust) {
            tLabelTamil += '+';
            tLabelEng += '+';
          }
          if (analysis.isRetrograde) {
            tLabelTamil += '*';
            tLabelEng += '*';
          }
          tLabelTamil += ')';
          tLabelEng += ')';

          chartPlanets.add(
            ChartPlanet(
              name: 'Transit ${analysis.name}',
              englishAbbreviation: tLabelEng,
              tamilAbbreviation: tLabelTamil,
              isRetrograde: analysis.isRetrograde,
              degreeInSign: analysis.transitLongitude % 30.0,
              textRed: true,
            ),
          );
        }
      }

      houses.add(
        ChartHouse(
          signNumber: signNum,
          signName: sign.name,
          gridRow: sign.row,
          gridCol: sign.col,
          planets: chartPlanets,
          isLagnaHouse: isNatalLagna,
        ),
      );
    }

    return ChartData(
      type: ChartType.rasi,
      centerTitle: isEnglish ? 'V1 Dual Rashi Chart' : 'V1 ராசிச் சக்கரம்',
      houses: houses,
    );
  }
}
