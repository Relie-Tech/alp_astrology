import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const linearEngine = AlpLinearBoundaryTimeEngine();
  const abEngine = AlpAbEngine();

  final birth = DateTime(1974, 12, 26, 9, 20, 0);
  const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;

  AlpAbResult abAt(DateTime event) {
    final window = linearEngine.calculateBoundariesSync(
      birthLagnaLongitude: birthLagna,
      birthDateTime: birth,
      eventLocalDateTime: event,
    );
    return abEngine.calculate(
      alpWindow: window,
      birthLagnaLongitude: birthLagna,
      birthDateTime: birth,
      eventLocalDateTime: event,
    );
  }

  double dmsInSign(double longitude) {
    final inSign = longitude % 30;
    return inSign;
  }

  group('AlpAbEngine — Thiruvarur Krithika', () {
    test('slot start — AB at 0° Mithuna (Mrigashira pada 3)', () {
      final window = linearEngine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: DateTime(2026, 6, 12, 9, 19, 30),
      );
      final ab = abEngine.calculate(
        alpWindow: window,
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: window.startTime,
      );

      expect(ab.activeRashiIndex, 2); // Mithuna
      expect(ab.slotIndex, 0);
      expect(dmsInSign(ab.abLongitude), closeTo(0, 0.001));

      final nakshatra = NakshatraResolver.resolve(ab.abLongitude);
      expect(nakshatra.name, 'Mrigashira');
      expect(nakshatra.pada, anyOf(2, 3));

      expect(ab.slotStartTime, window.startTime);
    });

    test('mid slot — AB ~21°31′ on 06-JUL-2026', () {
      final event = DateTime(2026, 7, 6, 15, 38, 43);
      final ab = abAt(event);

      expect(ab.activeRashiIndex, 2);
      final degrees = dmsInSign(ab.abLongitude);
      expect(degrees, closeTo(21 + 31 / 60 + 24 / 3600, 0.15));

      final nakshatra = NakshatraResolver.resolve(ab.abLongitude);
      expect(nakshatra.name, 'Punarvasu');
      expect(nakshatra.pada, 1);
    });

    test('early July — AB ~17°44′ on 02-JUL-2026', () {
      final event = DateTime(2026, 7, 2, 9, 17, 59);
      final ab = abAt(event);

      final degrees = dmsInSign(ab.abLongitude);
      expect(degrees, closeTo(17 + 44 / 60 + 25 / 3600, 0.2));
    });

    test('late November — AB ~27°45′ on 25-NOV-2026', () {
      final event = DateTime(2026, 11, 25, 23, 7, 3);
      final ab = abAt(event);

      expect(ab.activeRashiIndex, 6); // Thula (Libra)
      final degrees = dmsInSign(ab.abLongitude);
      expect(degrees, closeTo(27 + 45 / 60 + 50 / 3600, 0.2));
    });

    test('Mithuna slot end near 16-JUL-2026', () {
      final event = DateTime(2026, 6, 12, 9, 19, 30);
      final ab = abAt(event);

      expect(ab.slotEndTime.year, 2026);
      expect(ab.slotEndTime.month, 7);
      expect(ab.slotEndTime.day, 16);
    });
  });
}
