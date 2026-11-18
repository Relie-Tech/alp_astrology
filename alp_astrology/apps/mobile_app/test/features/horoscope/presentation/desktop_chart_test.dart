import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_house.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/chart_meta_footer_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/models/chart_display_style.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/models/chart_planet.dart';
import '../test_support/dasha_fixtures.dart';

HoroscopeResult _sampleResult({
  LagnamCalculationResult? lagnamResult,
}) {
  const rasiChart = RasiChart(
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

  return HoroscopeResult(
    clientName: 'Ravi',
    dateOfBirth: DateTime(1990, 5, 15),
    birthPlace: 'Chennai',
    lagnam: 'Makara',
    nakshatra: 'Uttara Ashadha',
    lagnamResult: lagnamResult ??
        const LagnamCalculationResult(
          signName: 'Makara',
          degree: 12.5,
          longitude: 282.5,
        ),
    planetResult: PlanetPositionCalculationResult(
      positions: [
        const PlanetPosition(planetName: 'Sun', signName: 'Kumbha'),
        const PlanetPosition(planetName: 'Moon', signName: 'Dhanu'),
        const PlanetPosition(
          planetName: 'Saturn',
          signName: 'Makara',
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
  group('ChartPlanet desktop labels', () {
    test('shows lagna compact label with gradient styling hook', () {
      const lagna = ChartPlanet(
        name: 'Lagna',
        englishAbbreviation: 'Lag',
        tamilAbbreviation: 'லக்',
        isLagna: true,
      );

      expect(
        lagna.label(
          useTamil: true,
          style: ChartDisplayStyle.desktopCompact,
        ),
        'லக்னம்',
      );
      expect(
        lagna.label(
          useTamil: false,
          style: ChartDisplayStyle.desktopCompact,
        ),
        'Lag',
      );
    });

    test('uses compact Tamil with retrograde plus and shadow parens', () {
      const mercury = ChartPlanet(
        name: 'Mercury',
        englishAbbreviation: 'Me',
        tamilAbbreviation: 'புத',
        isRetrograde: true,
      );
      const jupiter = ChartPlanet(
        name: 'Jupiter',
        englishAbbreviation: 'Ju',
        tamilAbbreviation: 'குரு',
      );
      const rahu = ChartPlanet(
        name: 'Rahu',
        englishAbbreviation: 'Ra',
        tamilAbbreviation: 'ராகு',
      );

      expect(
        mercury.label(
          useTamil: true,
          style: ChartDisplayStyle.desktopCompact,
        ),
        'புத+',
      );
      expect(
        jupiter.label(
          useTamil: true,
          style: ChartDisplayStyle.desktopCompact,
        ),
        '(குரு)',
      );
      expect(
        rahu.label(
          useTamil: true,
          style: ChartDisplayStyle.desktopCompact,
        ),
        '(ரா)',
      );
    });

    test('paid tier formats special symbols: * exalted, - debilitated, () shadow/retro', () {
      const sunMesha = ChartPlanet(
        name: 'Sun',
        englishAbbreviation: 'Su',
        tamilAbbreviation: 'சூ',
        signName: 'Mesha',
      );
      const sunTula = ChartPlanet(
        name: 'Sun',
        englishAbbreviation: 'Su',
        tamilAbbreviation: 'சூ',
        signName: 'Tula',
      );
      const jupKarkaRetro = ChartPlanet(
        name: 'Jupiter',
        englishAbbreviation: 'Ju',
        tamilAbbreviation: 'குரு',
        signName: 'Karka',
        isRetrograde: true,
      );
      const jupMakaraRetro = ChartPlanet(
        name: 'Jupiter',
        englishAbbreviation: 'Ju',
        tamilAbbreviation: 'குரு',
        signName: 'Makara',
        isRetrograde: true,
      );
      const rahu = ChartPlanet(
        name: 'Rahu',
        englishAbbreviation: 'Ra',
        tamilAbbreviation: 'ரா',
        signName: 'Vrishabha',
      );
      const ketu = ChartPlanet(
        name: 'Ketu',
        englishAbbreviation: 'Ke',
        tamilAbbreviation: 'கே',
        signName: 'Vrischika',
      );
      const moonOrdinary = ChartPlanet(
        name: 'Moon',
        englishAbbreviation: 'Mo',
        tamilAbbreviation: 'சந்',
        signName: 'Simha',
      );

      // Paid version (showSpecialSymbols: true)
      expect(sunMesha.label(useTamil: true, showSpecialSymbols: true), 'சூ*');
      expect(sunMesha.label(useTamil: false, showSpecialSymbols: true), 'Su*');
      expect(sunTula.label(useTamil: true, showSpecialSymbols: true), 'சூ-');
      expect(sunTula.label(useTamil: false, showSpecialSymbols: true), 'Su-');
      expect(jupKarkaRetro.label(useTamil: true, showSpecialSymbols: true), '(குரு)*');
      expect(jupKarkaRetro.label(useTamil: false, showSpecialSymbols: true), '(Ju)*');
      expect(jupMakaraRetro.label(useTamil: true, showSpecialSymbols: true), '(குரு)-');
      expect(jupMakaraRetro.label(useTamil: false, showSpecialSymbols: true), '(Ju)-');
      expect(rahu.label(useTamil: true, showSpecialSymbols: true), '(ரா)');
      expect(rahu.label(useTamil: false, showSpecialSymbols: true), '(Ra)');
      expect(ketu.label(useTamil: true, showSpecialSymbols: true), '(கே)');
      expect(ketu.label(useTamil: false, showSpecialSymbols: true), '(Ke)');
      expect(moonOrdinary.label(useTamil: true, showSpecialSymbols: true), 'சந்');
      expect(moonOrdinary.label(useTamil: false, showSpecialSymbols: true), 'Mo');

      // Free version (showSpecialSymbols: false)
      expect(sunMesha.label(useTamil: true, showSpecialSymbols: false), 'சூ');
      expect(sunMesha.label(useTamil: false, showSpecialSymbols: false), 'Su');
      expect(sunTula.label(useTamil: true, showSpecialSymbols: false), 'சூ');
      expect(sunTula.label(useTamil: false, showSpecialSymbols: false), 'Su');
      expect(jupKarkaRetro.label(useTamil: true, showSpecialSymbols: false), 'குரு');
      expect(jupKarkaRetro.label(useTamil: false, showSpecialSymbols: false), 'Ju');
      expect(rahu.label(useTamil: true, showSpecialSymbols: false), 'ரா');
      expect(rahu.label(useTamil: false, showSpecialSymbols: false), 'Ra');
      expect(ketu.label(useTamil: true, showSpecialSymbols: false), 'கே');
      expect(ketu.label(useTamil: false, showSpecialSymbols: false), 'Ke');
      expect(moonOrdinary.label(useTamil: true, showSpecialSymbols: false), 'சந்');
    });
  });

  group('ChartMetaFooterMapper', () {
    test('formats hora and dasha footer lines', () {
      final birth = DateTime(2004, 4, 4, 5, 3, 4);
      final eventMoment = DateTime(2026, 4, 19, 11, 42, 24);

      final birthDetails = BirthDetails(
        clientId: '1',
        name: 'Ravi',
        gender: ClientGender.male,
        dateOfBirth: birth,
        timeOfBirth: birth,
        country: 'India',
        state: 'TN',
        city: 'Chennai',
        timezone: 'Asia/Kolkata',
      );

      final sample = _sampleResult(
        lagnamResult: const LagnamCalculationResult(
          signName: 'Simha',
          degree: 0,
          longitude: 120,
        ),
      );

      final horaDasha = ChartMetaFooterMapper.horaDashaValues(
        result: sample,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: false,
        horaLord: 'Jupiter',
      );
      expect(horaDasha.hora, 'குரு');
      expect(horaDasha.dasha, contains('குரு-1'));
      expect(horaDasha.dasha.split('/'), hasLength(5));
    });
  });
}
