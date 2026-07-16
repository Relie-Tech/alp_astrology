import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_house.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/navamsa.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/chart_data_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/models/chart_data.dart';
import '../test_support/dasha_fixtures.dart';

HoroscopeResult _sampleResult() {
  const rasiChart = RasiChart(
    lagnaHouseNumber: 1,
    houses: [
      RasiHouse(
        houseNumber: 1,
        signName: 'Makara',
        occupants: ['Lagna', 'Saturn (R)'],
      ),
      RasiHouse(houseNumber: 2, signName: 'Kumbha', occupants: ['Sun']),
      RasiHouse(
        houseNumber: 3,
        signName: 'Meena',
        occupants: ['Venus'],
      ),
      RasiHouse(
        houseNumber: 4,
        signName: 'Mesha',
        occupants: ['Mercury'],
      ),
      RasiHouse(houseNumber: 5, signName: 'Vrishabha', occupants: ['Ketu']),
      RasiHouse(houseNumber: 6, signName: 'Mithuna', occupants: ['Jupiter', 'Rahu']),
      RasiHouse(houseNumber: 7, signName: 'Karka'),
      RasiHouse(houseNumber: 8, signName: 'Simha'),
      RasiHouse(
        houseNumber: 9,
        signName: 'Dhanu',
        occupants: ['Moon'],
      ),
      RasiHouse(houseNumber: 10, signName: 'Vrischika'),
      RasiHouse(houseNumber: 11, signName: 'Tula', occupants: ['Mars']),
      RasiHouse(houseNumber: 12, signName: 'Kanya'),
    ],
  );

  return HoroscopeResult(
    clientName: 'Ravi',
    dateOfBirth: DateTime(1990, 5, 15),
    birthPlace: 'Chennai',
    lagnam: 'Makara',
    nakshatra: 'Uttara Ashadha',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Makara',
      degree: 12.5,
    ),
    planetResult: PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(
          planetName: 'Moon',
          signName: 'Dhanu',
          degree: 26.75,
        ),
        PlanetPosition(
          planetName: 'Saturn',
          signName: 'Makara',
          degree: 8.33,
          isRetrograde: true,
        ),
      ],
    ),
    rasiChart: rasiChart,
    navamsaResult: const NavamsaCalculationResult(positions: []),
    navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
    nakshatraResult: const NakshatraCalculationResult(name: 'Uttara Ashadha'),
    dashaResult: buildTestDashaCalculationResult(),
  );
}

void main() {
  group('ChartDataMapper', () {
    test('maps rasi chart to fixed South Indian grid houses', () {
      final data = ChartDataMapper.fromHoroscopeResult(
        _sampleResult(),
        type: ChartType.rasi,
      );

      expect(data.centerTitle, 'Rasi Chart');
      expect(data.houses, hasLength(12));

      final makara = data.houses.firstWhere((house) => house.signName == 'Makara');
      expect(makara.gridRow, 2);
      expect(makara.gridCol, 0);
      expect(makara.isLagnaHouse, isTrue);
      expect(
        makara.planets.map((planet) => planet.englishAbbreviation),
        containsAll(['Lag', 'Sa']),
      );
      expect(
        makara.planets.firstWhere((planet) => planet.name == 'Saturn').label(
              useTamil: false,
            ),
        'Sa(R)',
      );

      final mithuna = data.houses.firstWhere((house) => house.signName == 'Mithuna');
      expect(mithuna.gridRow, 0);
      expect(mithuna.gridCol, 3);
      expect(
        mithuna.planets.map((planet) => planet.name),
        containsAll(['Jupiter', 'Rahu']),
      );
    });

    test('uses Tamil abbreviations when mapped', () {
      final data = ChartDataMapper.fromHoroscopeResult(
        _sampleResult(),
        type: ChartType.rasi,
      );
      final moonHouse = data.houses.firstWhere((house) => house.signName == 'Dhanu');
      final moon = moonHouse.planets.firstWhere((planet) => planet.name == 'Moon');

      expect(moon.label(useTamil: true), 'சந்');
      expect(moon.label(useTamil: false), 'Mo');
      expect(moon.degreeLabel(), '26°45\'');
    });

    test('maps sidereal degrees next to grahas in rasi chart', () {
      final data = ChartDataMapper.fromHoroscopeResult(
        _sampleResult(),
        type: ChartType.rasi,
      );

      final makara = data.houses.firstWhere((house) => house.signName == 'Makara');
      final lagna = makara.planets.firstWhere((planet) => planet.name == 'Lagna');
      final saturn = makara.planets.firstWhere((planet) => planet.name == 'Saturn');

      expect(lagna.degreeLabel(), '12°30\'');
      expect(saturn.degreeLabel(), '08°19\'');
    });

    test('maps navamsa chart to the same South Indian grid layout', () {
      const navamsaChart = NavamsaChart(
        lagnaHouseNumber: 1,
        houses: [
          RasiHouse(
            houseNumber: 1,
            signName: 'Tula',
            occupants: ['Lagna'],
          ),
          RasiHouse(houseNumber: 2, signName: 'Vrischika'),
          RasiHouse(
            houseNumber: 3,
            signName: 'Dhanu',
            occupants: ['Moon'],
          ),
          RasiHouse(
            houseNumber: 4,
            signName: 'Makara',
            occupants: ['Sun', 'Saturn (R)', 'Rahu'],
          ),
          RasiHouse(houseNumber: 5, signName: 'Kumbha', occupants: ['Mars']),
          RasiHouse(
            houseNumber: 6,
            signName: 'Meena',
            occupants: ['Venus'],
          ),
          RasiHouse(
            houseNumber: 7,
            signName: 'Mesha',
            occupants: ['Mercury'],
          ),
          RasiHouse(
            houseNumber: 8,
            signName: 'Vrishabha',
            occupants: ['Jupiter'],
          ),
          RasiHouse(houseNumber: 9, signName: 'Mithuna'),
          RasiHouse(houseNumber: 10, signName: 'Karka', occupants: ['Ketu']),
          RasiHouse(houseNumber: 11, signName: 'Simha'),
          RasiHouse(houseNumber: 12, signName: 'Kanya'),
        ],
      );

      final result = HoroscopeResult(
        clientName: 'Ravi',
        dateOfBirth: DateTime(1990, 5, 15),
        birthPlace: 'Chennai',
        lagnam: 'Makara',
        nakshatra: 'Uttara Ashadha',
        lagnamResult: const LagnamCalculationResult(signName: 'Makara'),
        planetResult: const PlanetPositionCalculationResult(positions: []),
        rasiChart: const RasiChart(lagnaHouseNumber: 1, houses: []),
        navamsaResult: const NavamsaCalculationResult(positions: []),
        navamsaChart: navamsaChart,
        nakshatraResult: const NakshatraCalculationResult(name: 'Uttara Ashadha'),
        dashaResult: _sampleResult().dashaResult,
      );

      final data = ChartDataMapper.fromHoroscopeResult(
        result,
        type: ChartType.navamsa,
      );

      expect(data.centerTitle, 'Navamsa Chart');
      expect(data.houses, hasLength(12));

      final tula = data.houses.firstWhere((house) => house.signName == 'Tula');
      expect(tula.gridRow, 3);
      expect(tula.gridCol, 2);
      expect(tula.isLagnaHouse, isTrue);

      final makara = data.houses.firstWhere((house) => house.signName == 'Makara');
      expect(makara.gridRow, 2);
      expect(makara.gridCol, 0);
      expect(
        makara.planets.map((planet) => planet.englishAbbreviation),
        containsAll(['Su', 'Sa', 'Ra']),
      );
    });

    test('places ALP in navamsa chart from event ALP longitude', () {
      const navamsaChart = NavamsaChart(
        lagnaHouseNumber: 1,
        houses: [
          RasiHouse(houseNumber: 1, signName: 'Mesha'),
          RasiHouse(houseNumber: 2, signName: 'Vrishabha'),
          RasiHouse(houseNumber: 3, signName: 'Mithuna'),
          RasiHouse(houseNumber: 4, signName: 'Karka'),
          RasiHouse(houseNumber: 5, signName: 'Simha'),
          RasiHouse(houseNumber: 6, signName: 'Kanya'),
          RasiHouse(houseNumber: 7, signName: 'Tula'),
          RasiHouse(houseNumber: 8, signName: 'Vrischika'),
          RasiHouse(houseNumber: 9, signName: 'Dhanu'),
          RasiHouse(houseNumber: 10, signName: 'Makara'),
          RasiHouse(houseNumber: 11, signName: 'Kumbha'),
          RasiHouse(houseNumber: 12, signName: 'Meena'),
        ],
      );

      final birth = DateTime(1990, 5, 15, 10, 30);
      final event = DateTime(2026, 7, 15, 12);
      const birthLagnaLongitude = 280.0;

      final result = HoroscopeResult(
        clientName: 'Ravi',
        dateOfBirth: birth,
        birthPlace: 'Chennai',
        lagnam: 'Makara',
        nakshatra: 'Uttara Ashadha',
        lagnamResult: const LagnamCalculationResult(
          signName: 'Makara',
          longitude: birthLagnaLongitude,
          degree: 10,
        ),
        planetResult: const PlanetPositionCalculationResult(positions: []),
        rasiChart: const RasiChart(lagnaHouseNumber: 1, houses: []),
        navamsaResult: const NavamsaCalculationResult(positions: []),
        navamsaChart: navamsaChart,
        nakshatraResult:
            const NakshatraCalculationResult(name: 'Uttara Ashadha'),
        dashaResult: buildTestDashaCalculationResult(),
      );

      final details = BirthDetails(
        clientId: 'c1',
        name: 'Ravi',
        gender: ClientGender.male,
        dateOfBirth: birth,
        timeOfBirth: birth,
        country: 'India',
        state: 'TN',
        city: 'Chennai',
        latitude: 13.08,
        longitude: 80.27,
        timezone: 'Asia/Kolkata',
      );

      final alpLongitude = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birth,
        moment: event,
      );
      final expectedSign = Navamsa.resolveFromLongitude(alpLongitude).signName;

      final data = ChartDataMapper.fromHoroscopeResult(
        result,
        type: ChartType.navamsa,
        birthDetails: details,
        eventMoment: event,
      );

      final houseWithAlp = data.houses.firstWhere(
        (house) => house.planets.any((planet) => planet.name == 'ALP'),
      );
      expect(houseWithAlp.signName, expectedSign);
    });
  });
}
