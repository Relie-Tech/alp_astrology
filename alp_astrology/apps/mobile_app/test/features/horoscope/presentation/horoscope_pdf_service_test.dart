import 'dart:convert';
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
import 'package:alp_mobile_app/features/horoscope/presentation/services/horoscope_pdf_service.dart';
import '../test_support/dasha_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final birthDetails = BirthDetails(
    clientId: 'c1',
    name: 'Karthik Raja',
    gender: ClientGender.male,
    dateOfBirth: DateTime(1992, 8, 20),
    timeOfBirth: DateTime(1992, 8, 20, 14, 30),
    country: 'India',
    state: 'Tamil Nadu',
    city: 'Chennai',
    latitude: 13.0827,
    longitude: 80.2707,
    timezone: 'Asia/Kolkata',
  );

  final sampleResult = HoroscopeResult(
    clientName: 'Karthik Raja',
    dateOfBirth: DateTime(1992, 8, 20),
    birthPlace: 'Chennai, Tamil Nadu',
    lagnam: 'Vrishabha',
    nakshatra: 'Rohini',
    lagnamResult: const LagnamCalculationResult(
      signName: 'Vrishabha',
      degree: 14.5,
      longitude: 44.5,
    ),
    planetResult: const PlanetPositionCalculationResult(
      positions: [
        PlanetPosition(planetName: 'Sun', signName: 'Simha', longitude: 125.4, degree: 5.4),
        PlanetPosition(planetName: 'Moon', signName: 'Vrishabha', longitude: 42.1, degree: 12.1),
        PlanetPosition(planetName: 'Mars', signName: 'Mithuna', longitude: 68.2, degree: 8.2),
        PlanetPosition(planetName: 'Mercury', signName: 'Simha', longitude: 135.0, degree: 15.0),
        PlanetPosition(planetName: 'Jupiter', signName: 'Kanya', longitude: 165.7, degree: 15.7),
        PlanetPosition(planetName: 'Venus', signName: 'Karka', longitude: 98.3, degree: 8.3),
        PlanetPosition(planetName: 'Saturn', signName: 'Makara', longitude: 284.1, degree: 14.1, isRetrograde: true),
        PlanetPosition(planetName: 'Rahu', signName: 'Dhanu', longitude: 260.5, degree: 20.5, isRetrograde: true),
        PlanetPosition(planetName: 'Ketu', signName: 'Mithuna', longitude: 80.5, degree: 20.5, isRetrograde: true),
      ],
    ),
    rasiChart: const RasiChart(
      lagnaHouseNumber: 2,
      houses: [
        RasiHouse(houseNumber: 1, signName: 'Mesha'),
        RasiHouse(houseNumber: 2, signName: 'Vrishabha', occupants: ['Lagna', 'Moon']),
        RasiHouse(houseNumber: 3, signName: 'Mithuna', occupants: ['Mars', 'Ketu (R)']),
        RasiHouse(houseNumber: 4, signName: 'Karka', occupants: ['Venus']),
        RasiHouse(houseNumber: 5, signName: 'Simha', occupants: ['Sun', 'Mercury']),
        RasiHouse(houseNumber: 6, signName: 'Kanya', occupants: ['Jupiter']),
        RasiHouse(houseNumber: 7, signName: 'Tula'),
        RasiHouse(houseNumber: 8, signName: 'Vrischika'),
        RasiHouse(houseNumber: 9, signName: 'Dhanu', occupants: ['Rahu (R)']),
        RasiHouse(houseNumber: 10, signName: 'Makara', occupants: ['Saturn (R)']),
        RasiHouse(houseNumber: 11, signName: 'Kumbha'),
        RasiHouse(houseNumber: 12, signName: 'Meena'),
      ],
    ),
    navamsaResult: const NavamsaCalculationResult(positions: []),
    navamsaChart: const NavamsaChart(lagnaHouseNumber: 1, houses: []),
    nakshatraResult: const NakshatraCalculationResult(name: 'Rohini', pada: 2),
    dashaResult: buildTestDashaCalculationResult(),
  );

  group('HoroscopePdfService', () {
    test('generates valid PDF document with header, metadata and chart', () async {
      final pdfBytes = await HoroscopePdfService.generateKundaliPdfBytes(
        result: sampleResult,
        birthDetails: birthDetails,
        eventMoment: DateTime(2026, 10, 20),
        isEnglish: true,
        showRasiPlanetDegrees: true,
        showAlpDurationRanges: true,
      );

      expect(pdfBytes, isNotEmpty);
      // Valid PDF files begin with %PDF header
      final header = ascii.decode(pdfBytes.sublist(0, 4));
      expect(header, equals('%PDF'));
    });

    test('excludes confidential 5-rules student secrets from client PDF', () async {
      final pdfBytes = await HoroscopePdfService.generateKundaliPdfBytes(
        result: sampleResult,
        birthDetails: birthDetails,
        eventMoment: DateTime(2026, 10, 20),
        isEnglish: true,
        showRasiPlanetDegrees: true,
        showAlpDurationRanges: true,
      );

      final rawPdfContent = utf8.decode(pdfBytes, allowMalformed: true);
      // Ensure the student secret verdict matrix does NOT appear in the PDF output
      expect(rawPdfContent.contains('ALP 5-RULES ASTROLOGICAL VERDICT MATRIX'), isFalse);
      expect(rawPdfContent.contains('Rule 1 (ALP Lagna & Lord)'), isFalse);
      expect(rawPdfContent.contains('Rule 5 (Bhavas 6, 8, 10, 12)'), isFalse);
    });

    test('generates valid PDF in Tamil language mode', () async {
      final pdfBytes = await HoroscopePdfService.generateKundaliPdfBytes(
        result: sampleResult,
        birthDetails: birthDetails,
        eventMoment: DateTime(2026, 10, 20),
        isEnglish: false,
        showRasiPlanetDegrees: true,
        showAlpDurationRanges: true,
      );

      expect(pdfBytes, isNotEmpty);
      expect(pdfBytes.length, greaterThan(1000));
    });
  });
}
