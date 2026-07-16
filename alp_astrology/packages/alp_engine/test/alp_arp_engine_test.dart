import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = AlpArpEngine();
  final birth = DateTime(1974, 12, 26, 9, 20, 0);
  const moon = 30 + 1 + 8 / 60 + 52 / 3600;

  AlpArpResult arpAt(DateTime event) {
    return engine.calculate(
      birthMoonLongitude: moon,
      birthDateTime: birth,
      eventLocalDateTime: event,
    );
  }

  double dmsInSign(double longitude) => longitude % 30;

  group('AlpArpEngine — Thiruvarur Krithika', () {
    test('06-JUL-2026 — Punarvasu pada 4 (reference UI)', () {
      final arp = arpAt(DateTime(2026, 7, 6, 18, 35, 51));
      final nakshatra = NakshatraResolver.resolve(arp.arpLongitude);

      expect(nakshatra.name, 'Punarvasu');
      expect(nakshatra.pada, 4);
      expect(dmsInSign(arp.arpLongitude), closeTo(0, 1.5));
    });

    test('02-JUL-2026 — golden ~03s 00°26′', () {
      final arp = arpAt(DateTime(2026, 7, 2, 9, 17, 59));
      final degrees = dmsInSign(arp.arpLongitude);

      expect(degrees, closeTo(0 + 26 / 60 + 37 / 3600, 0.15));

      final nakshatra = NakshatraResolver.resolve(arp.arpLongitude);
      expect(nakshatra.name, 'Punarvasu');
      expect(nakshatra.pada, anyOf(3, 4));
    });
  });
}
