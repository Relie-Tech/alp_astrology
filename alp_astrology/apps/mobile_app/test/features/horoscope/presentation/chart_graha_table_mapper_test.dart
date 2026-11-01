import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/chart_graha_table_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_support/dasha_fixtures.dart';

HoroscopeResult _sampleResult({double? mandiLongitude}) {
  return HoroscopeResult(
    clientName: 'Ravi',
    dateOfBirth: DateTime(1974, 12, 26),
    birthPlace: 'Thiruvarur',
    lagnam: 'Makara',
    nakshatra: 'Uttara Ashadha',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Makara',
      degree: 22.28,
      longitude: 292.28,
    ),
    planetResult: const PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(
          planetName: 'Sun',
          signName: 'Dhanu',
          degree: 10,
          longitude: 250,
          isRetrograde: false,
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

HoroscopeResult _fullResult() {
  return HoroscopeResult(
    clientName: 'Krithika',
    dateOfBirth: DateTime(1974, 12, 26),
    birthPlace: 'Thiruvarur',
    lagnam: 'Makara',
    nakshatra: 'Uttara Ashadha',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Makara',
      degree: 22.28,
      longitude: 292.28,
    ),
    planetResult: const PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(planetName: 'Sun', signName: 'Dhanu', longitude: 250.4),
        PlanetPosition(planetName: 'Moon', signName: 'Vrishabha', longitude: 31.1),
        PlanetPosition(planetName: 'Mars', signName: 'Vrischika', longitude: 227.2),
        PlanetPosition(planetName: 'Mercury', signName: 'Dhanu', longitude: 254.1),
        PlanetPosition(planetName: 'Jupiter', signName: 'Kumbha', longitude: 318.8),
        PlanetPosition(planetName: 'Venus', signName: 'Dhanu', longitude: 262.5),
        PlanetPosition(planetName: 'Saturn', signName: 'Mithuna', longitude: 82.8),
        PlanetPosition(planetName: 'Rahu', signName: 'Vrischika', longitude: 236.0),
        PlanetPosition(planetName: 'Ketu', signName: 'Vrishabha', longitude: 56.0),
      ],
    ),
    rasiChart: const RasiChart(lagnaHouseNumber: 1, houses: []),
    navamsaResult: const NavamsaCalculationResult(positions: []),
    navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
    nakshatraResult: const NakshatraCalculationResult(
      name: 'Uttara Ashadha',
      pada: 1,
    ),
    dashaResult: buildTestDashaCalculationResult(),
    mandiLongitude: 298.5, // Makara
  );
}

void main() {
  group('ChartGrahaTableMapper', () {
    final birth = BirthDetails(
      clientId: 'c1',
      name: 'Krithika',
      gender: ClientGender.female,
      dateOfBirth: DateTime(1974, 12, 26),
      timeOfBirth: DateTime(1974, 12, 26, 9, 20, 0),
      country: 'India',
      state: 'TN',
      city: 'Thiruvarur',
      latitude: 10.77,
      longitude: 79.63,
      timezone: 'Asia/Kolkata',
    );
    final event = DateTime(2026, 7, 2, 9, 17, 59);

    test('generates all 14 rows in exact order (ALP, ARP, AB, Lagna, 9 planets, Mandi)', () {
      final rows = ChartGrahaTableMapper.chartRows(
        result: _fullResult(),
        birthDetails: birth,
        eventMoment: event,
      );

      expect(rows.length, 14);

      final names = rows.map((r) => r.planetName).toList();
      expect(names, [
        'ALP',
        'ARP',
        'AB',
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
      ]);

      // Verify coordinate values
      for (final row in rows) {
        expect(row.longitude, isNotNull, reason: '${row.planetName} longitude should not be null');
        expect(row.rasi, isNotEmpty, reason: '${row.planetName} rasi should not be empty');
        expect(row.nakshatra, isNot('—'), reason: '${row.planetName} nakshatra should be resolved');
        expect(row.pada, inInclusiveRange(1, 4), reason: '${row.planetName} pada should be 1..4');
      }
    });

    test('places ALP and AB rows above Lagna when event moment is provided', () {
      final rows = ChartGrahaTableMapper.chartRows(
        result: _sampleResult(),
        birthDetails: birth,
        eventMoment: event,
      );

      expect(rows.first.planetName, 'ALP');
      expect(rows[1].planetName, 'AB');
      expect(rows[2].planetName, 'Lagna');
      expect(rows.first.nakshatra, isNot('—'));
      expect(rows.first.pada, isNotNull);
      expect(rows.first.longitude, isNotNull);
    });

    test('omits ALP, ARP, AB rows without event context', () {
      final rows = ChartGrahaTableMapper.chartRows(
        result: _sampleResult(),
      );

      expect(rows.first.planetName, 'Lagna');
    });
  });
}
