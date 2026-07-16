import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/mappers/tithi_soonya_rasi.dart';

void main() {
  group('TithiSoonyaRasi (திதிகளின் விஷ சூன்ய ராசிகள்)', () {
    test('பிரதமை & துவாதசி — துலாம், மகரம்', () {
      final pratipada = TithiSoonyaRasi.resolve(0, 6);
      expect(pratipada.tithiName, 'Pratipada');
      expect(pratipada.soonyaSigns.toSet(), {'Tula', 'Makara'});

      final dwadashi = TithiSoonyaRasi.resolve(0, 138);
      expect(dwadashi.tithiName, 'Dwadashi');
      expect(dwadashi.soonyaSigns.toSet(), {'Tula', 'Makara'});
    });

    test('துவிதியை & ஏகாதசி — தனுசு, மீனம்', () {
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 18),
        {'Dhanu', 'Meena'},
      );
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 126),
        {'Dhanu', 'Meena'},
      );
    });

    test('திருதியை — மகரம், சிம்மம்', () {
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 30),
        {'Makara', 'Simha'},
      );
    });

    test('சப்தமி — தனுசு, கடகம்', () {
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 78),
        {'Dhanu', 'Karka'},
      );
    });

    test('திரயோதசி — ரிஷபம், சிம்மம்', () {
      final trayodashi = TithiSoonyaRasi.resolve(10, 154);
      expect(trayodashi.tithiName, 'Trayodashi');
      expect(trayodashi.soonyaSigns.toSet(), {'Vrishabha', 'Simha'});
    });

    test('சதுர்த்தசி — தனுசு, மீனம், மிதுனம், கன்னி', () {
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 160),
        {'Dhanu', 'Meena', 'Mithuna', 'Kanya'},
      );
    });

    test('பௌர்ணமி / அமாவாசை — soonya இல்லை', () {
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 174),
        isEmpty,
      );
      expect(
        TithiSoonyaRasi.signsForLongitudes(sunLongitude: 0, moonLongitude: 354),
        isEmpty,
      );
    });
  });
}
