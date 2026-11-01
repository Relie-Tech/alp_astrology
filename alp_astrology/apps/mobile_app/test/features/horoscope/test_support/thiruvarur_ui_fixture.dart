import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_house.dart';

import 'dasha_fixtures.dart';

/// TEST ONLY — mock [HoroscopeResult] for Rule/chart **presentation** tests.
///
/// Does NOT run Swiss Ephemeris. Values are a frozen snapshot for UI mappers.
/// Old-app parity must use [thiruvarur_golden.json] + ephemeris integration tests.
///
/// Birth: 26-DEC-1974 09:20 Thiruvarur · Makara lagna 22°16′59″
abstract final class ThiruvarurUiFixture {
  static const double lagnaLongitudeDegrees =
      270 + 22 + 16 / 60 + 59 / 3600;

  static final eventMoment = DateTime(2026, 7, 1, 9, 20);

  static const _rasiChart = RasiChart(
    lagnaHouseNumber: 1,
    houses: [
      RasiHouse(
        houseNumber: 1,
        signName: 'Makara',
        occupants: ['Lagna', 'Saturn (R)'],
      ),
      RasiHouse(houseNumber: 2, signName: 'Kumbha', occupants: ['Sun']),
      RasiHouse(houseNumber: 3, signName: 'Meena', occupants: ['Venus']),
      RasiHouse(houseNumber: 4, signName: 'Mesha', occupants: ['Mercury']),
      RasiHouse(houseNumber: 5, signName: 'Vrishabha', occupants: ['Ketu']),
      RasiHouse(
        houseNumber: 6,
        signName: 'Mithuna',
        occupants: ['Jupiter', 'Rahu'],
      ),
      RasiHouse(houseNumber: 7, signName: 'Karka'),
      RasiHouse(houseNumber: 8, signName: 'Simha'),
      RasiHouse(houseNumber: 9, signName: 'Dhanu', occupants: ['Moon']),
      RasiHouse(houseNumber: 10, signName: 'Vrischika'),
      RasiHouse(houseNumber: 11, signName: 'Tula', occupants: ['Mars']),
      RasiHouse(houseNumber: 12, signName: 'Kanya'),
    ],
  );

  static HoroscopeResult horoscopeResult() {
    return HoroscopeResult(
      clientName: 'Ravi',
      dateOfBirth: DateTime(1974, 12, 26),
      birthPlace: 'Thiruvarur',
      lagnam: 'Makara',
      nakshatra: 'Uttara Ashadha',
      lagnamResult: LagnamCalculationResult(
        signName: 'Makara',
        degree: lagnaLongitudeDegrees - 270,
        longitude: lagnaLongitudeDegrees,
      ),
      planetResult: PlanetPositionCalculationResult(
        positions: [
          PlanetPosition(
            planetName: 'Saturn',
            signName: 'Makara',
            degree: 8.33,
            isRetrograde: true,
          ),
          PlanetPosition(planetName: 'Sun', signName: 'Kumbha', degree: 12),
          PlanetPosition(planetName: 'Venus', signName: 'Meena', degree: 5),
          PlanetPosition(planetName: 'Mercury', signName: 'Mesha', degree: 18),
          PlanetPosition(planetName: 'Ketu', signName: 'Vrishabha', degree: 22),
          PlanetPosition(planetName: 'Jupiter', signName: 'Mithuna', degree: 10),
          PlanetPosition(
            planetName: 'Rahu',
            signName: 'Mithuna',
            degree: 14,
            isRetrograde: true,
          ),
          PlanetPosition(planetName: 'Moon', signName: 'Dhanu', degree: 26.75),
          PlanetPosition(planetName: 'Mars', signName: 'Tula', degree: 4),
        ],
      ),
      rasiChart: _rasiChart,
      navamsaResult: const NavamsaCalculationResult(positions: []),
      navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
      nakshatraResult: const NakshatraCalculationResult(name: 'Uttara Ashadha'),
      dashaResult: buildTestDashaCalculationResult(),
      mandiLongitude: 298.5,
    );
  }

  static BirthDetails birthDetails({HoroscopeResult? result}) {
    final r = result ?? horoscopeResult();
    return BirthDetails(
      clientId: 'c1',
      name: r.clientName,
      gender: ClientGender.male,
      dateOfBirth: DateTime(1974, 12, 26),
      timeOfBirth: DateTime(1974, 12, 26, 9, 20),
      country: 'India',
      state: 'TN',
      city: 'Thiruvarur',
      latitude: 10.77269,
      longitude: 79.6368,
      timezone: 'Asia/Kolkata',
    );
  }
}
