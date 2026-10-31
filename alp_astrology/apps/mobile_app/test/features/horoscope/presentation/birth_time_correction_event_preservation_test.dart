import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/horoscope_result.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/horoscope_charts_summary_mapper.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/rasi_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_chart.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';
import '../test_support/dasha_fixtures.dart';

void main() {
  group('Birth Date & Time Correction & Event Moment Preservation', () {
    final originalBirth = BirthDetails(
      clientId: 'client-vsk',
      name: 'VSK',
      gender: ClientGender.male,
      dateOfBirth: DateTime(1971, 9, 3),
      timeOfBirth: DateTime(1971, 9, 3, 14, 36, 0),
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    test('withBirthTime creates new birth details with updated time of birth', () {
      final correctedTime = DateTime(1971, 9, 3, 14, 31, 0);
      final corrected = originalBirth.withBirthTime(correctedTime);

      expect(corrected.timeOfBirth.hour, 14);
      expect(corrected.timeOfBirth.minute, 31);
      expect(corrected.timeOfBirth.second, 0);
      expect(corrected.dateOfBirth, DateTime(1971, 9, 3));
      expect(corrected.city, 'Chennai');
      expect(corrected.latitude, 13.0827);
    });

    test('withBirthDate creates new birth details with updated date of birth', () {
      final correctedDate = DateTime(1971, 6, 3);
      final corrected = originalBirth.withBirthDate(correctedDate);

      expect(corrected.dateOfBirth.year, 1971);
      expect(corrected.dateOfBirth.month, 6);
      expect(corrected.dateOfBirth.day, 3);
      expect(corrected.timeOfBirth.hour, 14);
      expect(corrected.timeOfBirth.minute, 36);
      expect(corrected.timeOfBirth.second, 0);
      expect(corrected.city, 'Chennai');
    });

    test('HoroscopeChartsSummaryMapper calculates age and client details preserving transit event date', () {
      final pastEvent = DateTime(2011, 10, 31, 8, 50, 3);
      const rasiChart = RasiChart(lagnaHouseNumber: 1, houses: []);
      const navamsaChart = NavamsaChart(lagnaHouseNumber: 1, houses: []);

      final dummyResult = HoroscopeResult(
        clientName: 'VSK',
        dateOfBirth: DateTime(1971, 9, 3),
        birthPlace: 'Chennai',
        lagnam: 'Makara',
        nakshatra: 'Uttara Ashadha',
        lagnamResult: const LagnamCalculationResult(
          signName: 'Makara',
          degree: 10,
        ),
        nakshatraResult: const NakshatraCalculationResult(
          name: 'Uttara Ashadha',
        ),
        navamsaResult: const NavamsaCalculationResult(positions: []),
        navamsaChart: navamsaChart,
        planetResult: const PlanetPositionCalculationResult(positions: []),
        rasiChart: rasiChart,
        dashaResult: buildTestDashaCalculationResult(),
      );

      final summaryBefore = HoroscopeChartsSummaryMapper.getData(
        result: dummyResult,
        birthDetails: originalBirth,
        eventMoment: pastEvent,
        isEnglish: false,
      );

      expect(summaryBefore.ageLine, contains('40y'));
      expect(summaryBefore.clientDetails, contains('14:36:0'));

      final correctedBirth = originalBirth.withBirthTime(DateTime(1971, 9, 3, 14, 31, 0));
      final summaryAfter = HoroscopeChartsSummaryMapper.getData(
        result: dummyResult,
        birthDetails: correctedBirth,
        eventMoment: pastEvent,
        isEnglish: false,
      );

      expect(summaryAfter.ageLine, contains('40y'));
      expect(summaryAfter.clientDetails, contains('14:31:0'));
    });
  });
}

