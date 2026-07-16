import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpSiderealCalibration', () {
    test('inventor parity subtracts configured arcseconds', () {
      const calibration = AlpSiderealCalibration.inventorLahiriParity;
      const raw = 292.2836111111111; // 22°17′00″
      final adjusted = calibration.apply(raw);
      expect((raw - adjusted) * 3600, closeTo(1, 1e-9));
    });
  });

  group('AlpProgressionCalibration', () {
    test('secondsPerVikalai derives from tropical zodiac cycle', () {
      const calibration = AlpProgressionCalibration.legacy;
      expect(
        calibration.secondsPerVikalai,
        closeTo(2880 * 365.25 / 360, 1e-9),
      );
    });

    test('legacy profile at 2026-07-01 09:20 matches inventor ALP in-sign DMS',
        () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 7, 1, 9, 20, 0);
      const birthLagna = 270.0 + 22 + 16 / 60 + 59 / 3600;

      final alp = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        moment: event,
      );

      final inSign = alp - 60;
      final d = inSign.floor();
      final m = ((inSign - d) * 60).floor();
      final s = (((inSign - d) * 60 - m) * 60).floor();

      expect(d, 26);
      expect(m, 49);
      expect(s, closeTo(30, 1));
    });
  });
}
