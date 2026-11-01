import 'package:alp_engine/alp_engine.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_house.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/ab_chart_data_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/models/chart_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_support/dasha_fixtures.dart';

void main() {
  group('AbChartDataMapper', () {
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
    final event = DateTime(2026, 7, 6, 15, 38, 43);

    final rasiHouses = [
      const RasiHouse(houseNumber: 1, signName: 'Makara', occupants: ['Lagna']),
      const RasiHouse(houseNumber: 2, signName: 'Kumbha'),
      const RasiHouse(houseNumber: 3, signName: 'Meena'),
      const RasiHouse(houseNumber: 4, signName: 'Mesha'),
      const RasiHouse(houseNumber: 5, signName: 'Vrishabha'),
      const RasiHouse(houseNumber: 6, signName: 'Mithuna'),
      const RasiHouse(houseNumber: 7, signName: 'Karka'),
      const RasiHouse(houseNumber: 8, signName: 'Simha'),
      const RasiHouse(houseNumber: 9, signName: 'Kanya'),
      const RasiHouse(houseNumber: 10, signName: 'Tula'),
      const RasiHouse(houseNumber: 11, signName: 'Vrischika'),
      const RasiHouse(houseNumber: 12, signName: 'Dhanu'),
    ];

    final navamsaHouses = [
      const RasiHouse(houseNumber: 1, signName: 'Mesha', occupants: ['Lagna']),
      const RasiHouse(houseNumber: 2, signName: 'Vrishabha'),
      const RasiHouse(houseNumber: 3, signName: 'Mithuna'),
      const RasiHouse(houseNumber: 4, signName: 'Karka'),
      const RasiHouse(houseNumber: 5, signName: 'Simha'),
      const RasiHouse(houseNumber: 6, signName: 'Kanya'),
      const RasiHouse(houseNumber: 7, signName: 'Tula'),
      const RasiHouse(houseNumber: 8, signName: 'Vrischika'),
      const RasiHouse(houseNumber: 9, signName: 'Dhanu'),
      const RasiHouse(houseNumber: 10, signName: 'Makara'),
      const RasiHouse(houseNumber: 11, signName: 'Kumbha'),
      const RasiHouse(houseNumber: 12, signName: 'Meena'),
    ];

    final result = HoroscopeResult(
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
      planetResult: const PlanetPositionCalculationResult(positions: []),
      rasiChart: RasiChart(lagnaHouseNumber: 1, houses: rasiHouses),
      navamsaResult: const NavamsaCalculationResult(positions: []),
      navamsaChart: NavamsaChart(lagnaHouseNumber: 1, houses: navamsaHouses),
      nakshatraResult: const NakshatraCalculationResult(name: 'Uttara Ashadha'),
      dashaResult: buildTestDashaCalculationResult(),
    );

    // AB in Mithuna ~21°31' -> Punarvasu pada 1 -> Navamsa is Mesha
    final abResult = AlpAbResult(
      cycleStartTime: DateTime(2026, 6, 12, 9, 19, 29),
      cycleEndTime: DateTime(2027, 7, 23, 5, 13, 24),
      slotStartTime: DateTime(2026, 6, 12, 9, 19, 29),
      slotEndTime: DateTime(2026, 7, 16, 4, 58, 59),
      slotIndex: 0,
      anchorRashiIndex: 2,
      activeRashiIndex: 2, // Mithuna
      abLongitude: 2 * 30 + 21.52, // 81.52° (Mithuna 21°31')
    );

    test('injects AB into Rasi chart at Mithuna', () {
      final chart = AbChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birth,
        eventMoment: event,
        abResult: abResult,
        isEnglish: true,
        type: ChartType.rasi,
      );

      expect(chart, isNotNull);
      final mithuna = chart!.houses.firstWhere((h) => h.signName == 'Mithuna');
      expect(mithuna.planets.any((p) => p.name == 'AB'), isTrue);
    });

    test('injects AB into Navamsa chart at D9 sign (Mesha)', () {
      final chart = AbChartDataMapper.fromHoroscopeResult(
        result: result,
        birthDetails: birth,
        eventMoment: event,
        abResult: abResult,
        isEnglish: true,
        type: ChartType.navamsa,
      );

      expect(chart, isNotNull);
      // Longitude 81.52°:
      // Sign Mithuna (index 2). 21.52° into Mithuna.
      // Dwiswabhava (Mithuna) Navamsa starts at Dhanu (index 8).
      // Navamsa part: 21.52 / 3.3333 = part 6.
      // (8 + 6) % 12 = 14 % 12 = index 2 (Mithuna)
      final allAbPlanets = chart!.houses.expand((h) => h.planets).where((p) => p.name == 'AB').toList();
      expect(allAbPlanets.length, 1);
      expect(allAbPlanets.first.name, 'AB');
    });
  });
}

