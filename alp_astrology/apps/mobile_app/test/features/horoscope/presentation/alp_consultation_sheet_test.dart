import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
import 'package:alp_mobile_app/features/horoscope/presentation/widgets/alp_consultation_sheet.dart';
import '../test_support/dasha_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final birthDetails = BirthDetails(
    clientId: 'c1',
    name: 'Vsk',
    gender: ClientGender.male,
    dateOfBirth: DateTime(1971, 9, 3),
    timeOfBirth: DateTime(1971, 9, 3, 14, 36),
    country: 'India',
    state: 'Tamil Nadu',
    city: 'Chennai',
    latitude: 13.0827,
    longitude: 80.2707,
    timezone: 'Asia/Kolkata',
  );

  final sampleResult = HoroscopeResult(
    clientName: 'Vsk',
    dateOfBirth: DateTime(1971, 9, 3),
    birthPlace: 'Chennai, Tamil Nadu',
    lagnam: 'Dhanu',
    nakshatra: 'Shravana',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Dhanu',
      degree: 18.6,
      longitude: 258.6,
    ),
    planetResult: const PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(planetName: 'Sun', signName: 'Simha', longitude: 136.75, degree: 16.75),
        PlanetPosition(planetName: 'Moon', signName: 'Makara', longitude: 292.02, degree: 22.02),
        PlanetPosition(planetName: 'Mars', signName: 'Makara', longitude: 288.68, degree: 18.68, isRetrograde: true),
        PlanetPosition(planetName: 'Mercury', signName: 'Simha', longitude: 124.13, degree: 4.13, isRetrograde: true),
        PlanetPosition(planetName: 'Jupiter', signName: 'Vrischika', longitude: 215.52, degree: 5.52),
        PlanetPosition(planetName: 'Venus', signName: 'Simha', longitude: 138.55, degree: 18.55),
        PlanetPosition(planetName: 'Saturn', signName: 'Vrishabha', longitude: 42.84, degree: 12.84),
        PlanetPosition(planetName: 'Rahu', signName: 'Makara', longitude: 290.96, degree: 20.96, isRetrograde: true),
        PlanetPosition(planetName: 'Ketu', signName: 'Karka', longitude: 110.96, degree: 20.96, isRetrograde: true),
      ],
    ),
    rasiChart: const RasiChart(
      lagnaHouseNumber: 9,
      houses: [
        RasiHouse(houseNumber: 1, signName: 'Mesha'),
        RasiHouse(houseNumber: 2, signName: 'Vrishabha', occupants: ['Saturn']),
        RasiHouse(houseNumber: 3, signName: 'Mithuna'),
        RasiHouse(houseNumber: 4, signName: 'Karka', occupants: ['Ketu (R)']),
        RasiHouse(houseNumber: 5, signName: 'Simha', occupants: ['Sun', 'Mercury (R)', 'Venus']),
        RasiHouse(houseNumber: 6, signName: 'Kanya'),
        RasiHouse(houseNumber: 7, signName: 'Tula'),
        RasiHouse(houseNumber: 8, signName: 'Vrischika', occupants: ['Jupiter']),
        RasiHouse(houseNumber: 9, signName: 'Dhanu', occupants: ['Lagna']),
        RasiHouse(houseNumber: 10, signName: 'Makara', occupants: ['Moon', 'Mars (R)', 'Rahu (R)']),
        RasiHouse(houseNumber: 11, signName: 'Kumbha'),
        RasiHouse(houseNumber: 12, signName: 'Meena'),
      ],
    ),
    navamsaResult: const NavamsaCalculationResult(positions: []),
    navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
    nakshatraResult: const NakshatraCalculationResult(name: 'Shravana', pada: 4),
    dashaResult: buildTestDashaCalculationResult(),
  );

  group('AlpConsultationSheet Widget Tests', () {
    testWidgets('renders completely in English mode with zero missing labels', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AlpConsultationSheet(
                result: sampleResult,
                birthDetails: birthDetails,
                eventMoment: DateTime(2026, 10, 27),
                isEnglish: true,
              ),
            ),
          ),
        ),
      );

      // Verify English headings and content
      expect(find.text('ALP ASTROLOGY'), findsOneWidget);
      expect(find.text('OFFICIAL CHART'), findsOneWidget);
      expect(find.text('Name: '), findsOneWidget);
      expect(find.text('Vsk'), findsOneWidget);
      expect(find.text('(MALE)'), findsOneWidget);
      expect(find.text('Janma Lagna: '), findsOneWidget);
      expect(find.text('Janma Star: '), findsOneWidget);
      expect(find.text('AKSHAYA LAGNA PADDATHI'), findsOneWidget);
      expect(find.text('SOUTH INDIAN RASI CHART (D1)'), findsOneWidget);
      expect(find.text('PLANETARY POSITIONS & NAKSHATRA COORDINATES'), findsOneWidget);
      expect(find.text('Ayanamsa: Lahiri (Chitra Paksha)'), findsOneWidget);
      expect(find.text('Graha'), findsNWidgets(2)); // two sub-tables
      expect(find.text('Spudam'), findsNWidgets(2));
      expect(find.text('DASHA & PROGRESSION STATUS'), findsOneWidget);
      expect(find.text('CONSULTATION & REMARKS'), findsOneWidget);
      expect(find.text('Astrologer Signature'), findsOneWidget);
    });

    testWidgets('renders completely in Tamil mode with full Tamil localization and no broken text', (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AlpConsultationSheet(
                result: sampleResult,
                birthDetails: birthDetails,
                eventMoment: DateTime(2026, 10, 27),
                isEnglish: false,
              ),
            ),
          ),
        ),
      );

      // Verify Tamil headings and content
      expect(find.text('அட்சய லக்ன பத்ததி (ALP)'), findsOneWidget);
      expect(find.text('அங்கீகரிக்கப்பட்ட ஜாதகம்'), findsOneWidget);
      expect(find.text('பெயர்: '), findsOneWidget);
      expect(find.text('Vsk'), findsOneWidget);
      expect(find.text('(ஆண்)'), findsOneWidget);
      expect(find.text('ஜென்ம லக்னம்: '), findsOneWidget);
      expect(find.text('ஜென்ம நட்சத்திரம்: '), findsOneWidget);
      expect(find.text('நடப்பு ALP லக்னம்: '), findsOneWidget);
      expect(find.textContaining('நடப்பு ALP லக்னம்:'), findsNWidgets(3));
      expect(find.text('அட்சய லக்ன பத்ததி'), findsOneWidget);
      expect(find.text('தென்னிந்திய ராசிச் சக்கரம் (D1)'), findsOneWidget);
      expect(find.text('நவகிரக ஸ்புடங்கள் & நட்சத்திர நிலைகள்'), findsOneWidget);
      expect(find.text('அயனாம்சம்: லஹிரி (சித்ர பக்ஷம்)'), findsOneWidget);
      expect(find.text('கிரகம்'), findsNWidgets(2));
      expect(find.text('ராசி'), findsNWidgets(2));
      expect(find.text('ஸ்புடம்'), findsNWidgets(2));
      expect(find.text('நட்சத்திரம்'), findsNWidgets(2));
      expect(find.text('அதிபதி'), findsNWidgets(2));
      expect(find.text('தசா & லக்ன கால விவரம்'), findsOneWidget);
      expect(find.text('ஆலோசனைக் குறிப்புகள்'), findsOneWidget);
      expect(find.text('ஜோதிடர் கையொப்பம்'), findsOneWidget);

      // Verify Tamil planet names are present in the table
      expect(find.text('சூரியன்'), findsWidgets);
      expect(find.text('சந்திரன்'), findsWidgets);
      expect(find.text('செவ்வாய்'), findsWidgets);
      expect(find.text('புதன்'), findsWidgets);
      expect(find.text('குரு'), findsWidgets);
      expect(find.text('சுக்கிரன்'), findsWidgets);
      expect(find.text('சனி'), findsWidgets);
      expect(find.text('ராகு'), findsWidgets);
      expect(find.text('கேது'), findsWidgets);
    });
  });
}
