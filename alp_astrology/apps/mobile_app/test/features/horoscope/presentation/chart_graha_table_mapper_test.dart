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

HoroscopeResult _sampleResult() {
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
  );
}

void main() {
  group('ChartGrahaTableMapper', () {
    test('places ALP row above Lagna when event moment is provided', () {
      final birth = BirthDetails(
        clientId: 'c1',
        name: 'Ravi',
        gender: ClientGender.male,
        dateOfBirth: DateTime(1974, 12, 26),
        timeOfBirth: DateTime(1974, 12, 26, 9, 20, 0),
        country: 'India',
        state: 'TN',
        city: 'Thiruvarur',
        latitude: 10.77,
        longitude: 79.63,
        timezone: 'Asia/Kolkata',
      );
      final event = DateTime(2026, 6, 29, 17, 39, 59);

      final rows = ChartGrahaTableMapper.chartRows(
        result: _sampleResult(),
        birthDetails: birth,
        eventMoment: event,
      );

      expect(rows.first.planetName, 'ALP');
      expect(rows[1].planetName, 'Lagna');
      expect(rows.first.nakshatra, isNot('—'));
      expect(rows.first.pada, isNotNull);
      expect(rows.first.longitude, isNotNull);
    });

    test('omits ALP row without event context', () {
      final rows = ChartGrahaTableMapper.chartRows(
        result: _sampleResult(),
      );

      expect(rows.first.planetName, 'Lagna');
    });
  });
}
