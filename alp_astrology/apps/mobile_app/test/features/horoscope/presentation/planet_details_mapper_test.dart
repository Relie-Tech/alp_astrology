import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/planet_details_mapper.dart';
import '../test_support/dasha_fixtures.dart';

HoroscopeResult _sampleResult({double? mandiLongitude}) {
  return HoroscopeResult(
    clientName: 'Ravi',
    dateOfBirth: DateTime(1990, 5, 15),
    birthPlace: 'Chennai',
    lagnam: 'Makara',
    nakshatra: 'Uttara Ashadha',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Makara',
      degree: 12.5,
      longitude: 282.5,
    ),
    planetResult: const PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(
          planetName: 'Sun',
          signName: 'Vrishabha',
          degree: 1.2,
          longitude: 31.2,
          isRetrograde: false,
        ),
        PlanetPosition(
          planetName: 'Moon',
          signName: 'Dhanu',
          degree: 10.0,
          longitude: 250.0,
          isRetrograde: false,
        ),
        PlanetPosition(
          planetName: 'Mars',
          signName: 'Mithuna',
          degree: 5.0,
          longitude: 65.0,
        ),
        PlanetPosition(
          planetName: 'Mercury',
          signName: 'Mesha',
          degree: 20.0,
          longitude: 20.0,
        ),
        PlanetPosition(
          planetName: 'Jupiter',
          signName: 'Karka',
          degree: 15.0,
          longitude: 105.0,
        ),
        PlanetPosition(
          planetName: 'Venus',
          signName: 'Meena',
          degree: 8.0,
          longitude: 338.0,
        ),
        PlanetPosition(
          planetName: 'Saturn',
          signName: 'Makara',
          degree: 18.0,
          longitude: 288.0,
          isRetrograde: true,
        ),
        PlanetPosition(
          planetName: 'Rahu',
          signName: 'Mithuna',
          degree: 12.0,
          longitude: 72.0,
        ),
        PlanetPosition(
          planetName: 'Ketu',
          signName: 'Dhanu',
          degree: 12.0,
          longitude: 252.0,
        ),
      ],
    ),
    rasiChart: const RasiChart(lagnaHouseNumber: 1, houses: []),
    navamsaResult: const NavamsaCalculationResult(positions: []),
    navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
    nakshatraResult: const NakshatraCalculationResult(
      name: 'Purva Ashadha',
      pada: 2,
    ),
    dashaResult: buildTestDashaCalculationResult(),
    mandiLongitude: mandiLongitude,
  );
}

void main() {
  group('PlanetDetailsMapper', () {
    test('sorts grahas in traditional order with lagna first', () {
      final rows = PlanetDetailsMapper.fromHoroscopeResult(_sampleResult());

      expect(
        rows.map((row) => row.planetName).toList(),
        [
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
        ],
      );
    });

    test('maps longitude, rasi, nakshatra, pada, and retrograde status', () {
      final rows = PlanetDetailsMapper.fromHoroscopeResult(_sampleResult());

      final lagna = rows.first;
      expect(lagna.rasi, 'Makara');
      expect(lagna.longitudeLabel, '282.50°');
      expect(lagna.nakshatra, isNot('—'));
      expect(lagna.pada, isNotNull);
      expect(lagna.isRetrograde, isFalse);

      final saturn = rows.firstWhere((row) => row.planetName == 'Saturn');
      expect(saturn.isRetrograde, isTrue);
      expect(saturn.retrogradeLabel, 'Retrograde');
      expect(saturn.rasi, 'Makara');
    });

    test('includes Mandi when mandiLongitude is present', () {
      final rows = PlanetDetailsMapper.fromHoroscopeResult(_sampleResult(mandiLongitude: 298.5));

      expect(
        rows.map((row) => row.planetName).toList(),
        [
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
        ],
      );
      expect(rows.last.planetName, 'Mandi');
      expect(rows.last.rasi, 'Makara');
      expect(rows.last.longitude, 298.5);
    });
  });
}
