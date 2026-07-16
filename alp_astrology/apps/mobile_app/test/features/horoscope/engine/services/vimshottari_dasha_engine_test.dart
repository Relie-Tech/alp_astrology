import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/services/vimshottari_dasha_engine.dart';
import 'package:alp_mobile_app/features/horoscope/engine/utils/nakshatra.dart';

void main() {
  group('VimshottariDashaEngine', () {
    const engine = VimshottariDashaEngine();
    final birthDate = DateTime(1990, 5, 15, 10, 30);
    const moonLongitude = 269.842249;
    const nakshatraName = 'Uttara Ashadha';

    test('maps nakshatra to birth mahadasha lord', () {
      final nakshatraIndex = Nakshatra.names.indexOf(nakshatraName);
      expect(VimshottariDashaEngine.lords[nakshatraIndex % 9], 'Sun');
    });

    test('calculates balance at birth from Moon longitude', () {
      final result = engine.calculate(
        moonLongitude: moonLongitude,
        nakshatraName: nakshatraName,
        birthDate: birthDate,
        referenceDate: DateTime(2025, 6, 16),
      );

      expect(result.balanceAtBirth.lord, 'Sun');
      expect(result.balanceAtBirth.years, closeTo(4.57, 0.02));
      expect(result.balanceAtBirth.yearsPart, greaterThan(0));
    });

    test('builds mahadasha timeline from birth', () {
      final result = engine.calculate(
        moonLongitude: moonLongitude,
        nakshatraName: nakshatraName,
        birthDate: birthDate,
        referenceDate: DateTime(2025, 6, 16),
      );

      expect(result.timeline.mahadashas, hasLength(18));
      expect(result.timeline.mahadashas.first.lord, 'Sun');
      expect(result.timeline.mahadashas.first.startAt, birthDate);
      expect(
        result.timeline.mahadashas[1].lord,
        VimshottariDashaEngine.lords[3],
      );
      final secondStart = result.timeline.mahadashas[1].startAt;
      expect(
        secondStart.hour != birthDate.hour ||
            secondStart.minute != birthDate.minute,
        isTrue,
        reason: 'Mahadasha transitions should use fractional time, not only whole days',
      );
    });

    test('resolves current mahadasha for reference date', () {
      final result = engine.calculate(
        moonLongitude: moonLongitude,
        nakshatraName: nakshatraName,
        birthDate: birthDate,
        referenceDate: DateTime(2025, 6, 16),
      );

      expect(result.currentMahadasha.lord, 'Rahu');
      expect(
        result.currentMahadasha.contains(DateTime(2025, 6, 16)),
        isTrue,
      );
      expect(result.balanceRemaining.lord, 'Rahu');
      expect(result.balanceRemaining.yearsPart, greaterThan(0));
      expect(result.balanceRemaining.monthsPart, lessThan(12));
    });

    test('throws when nakshatra does not match Moon longitude', () {
      expect(
        () => engine.calculate(
          moonLongitude: moonLongitude,
          nakshatraName: 'Ashwini',
          birthDate: birthDate,
        ),
        throwsArgumentError,
      );
    });
  });
}
