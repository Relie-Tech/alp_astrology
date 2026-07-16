import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/utils/sidereal_longitude_formatter.dart';

void main() {
  group('SiderealLongitudeFormatter', () {
    test('formats longitude in sign 0 as 00s DD° MM\' SS"', () {
      const longitude = 26 + 41 / 60 + 37 / 3600;
      expect(
        SiderealLongitudeFormatter.format(longitude),
        "00s 26° 41' 37\"",
      );
    });

    test('formats longitude in sign 2', () {
      const longitude = 2 * 30 + 1 + 7 / 60 + 45 / 3600;
      expect(
        SiderealLongitudeFormatter.format(longitude),
        "02s 01° 07' 45\"",
      );
    });
  });
}
