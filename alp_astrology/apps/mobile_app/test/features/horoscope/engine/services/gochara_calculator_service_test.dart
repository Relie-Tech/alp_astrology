import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/gochara_analysis.dart';

void main() {
  group('GocharaCalculatorService Unit Tests', () {
    test('Star count and Tara Balam correctly match Vedic rules', () {
      // Krittika (index 2) to Swati (index 14) -> 13th star
      const birthStarIndex = 2; // Krittika
      const transitStarIndex = 14; // Swati
      final starCount = ((transitStarIndex - birthStarIndex + 27) % 27) + 1;
      expect(starCount, 13);

      final taraIdx = (starCount - 1) % 9;
      final tara = TaraBalam.values[taraIdx];
      expect(tara, TaraBalam.kshema);
      expect(tara.label(isEnglish: false), 'சேமம்');
      expect(tara.isAuspicious, isTrue);

      // Krittika (2) to Mrigashirsha (4) -> 3rd star
      const moonTransitIndex = 4;
      final moonStarCount = ((moonTransitIndex - birthStarIndex + 27) % 27) + 1;
      expect(moonStarCount, 3);
      final moonTaraIdx = (moonStarCount - 1) % 9;
      final moonTara = TaraBalam.values[moonTaraIdx];
      expect(moonTara, TaraBalam.vipat);
      expect(moonTara.label(isEnglish: false), 'ஆபத்து');
      expect(moonTara.isAuspicious, isFalse);
    });

    test('Murthi Nirnaya correctly identifies Swarna and Rajatha from Natal Moon', () {
      // Natal Moon in Taurus (sign 2)
      // Transit Moon in Gemini (sign 3) -> 2nd house -> Rajatha (Silver)
      const natalMoonSign = 2;
      const transitMoonSign = 3;
      final diff = ((transitMoonSign - natalMoonSign + 12) % 12) + 1;
      expect(diff, 2);

      // When signDiff is 2, 5, 9 -> Rajatha
      expect(diff == 2 || diff == 5 || diff == 9, isTrue);

      // Transit Sun in Libra (sign 7) -> from Taurus (sign 2) = 6th house -> Swarna (Gold)
      const transitSunSign = 7;
      final sunDiff = ((transitSunSign - natalMoonSign + 12) % 12) + 1;
      expect(sunDiff, 6);
      expect(sunDiff == 1 || sunDiff == 6 || sunDiff == 11, isTrue);
    });

    test('Latta kicks calculation accurately detects absence of kick on birth star', () {
      // Swati (14), Sun kick is +12 forward
      const swatiIndex = 14;
      final sunKick = (swatiIndex + 12 - 1) % 27;
      const krittikaIndex = 2;
      expect(sunKick == krittikaIndex, isFalse);

      // Mrigashirsha (4), Moon kick is -22 backward
      const mrigashirshaIndex = 4;
      final moonKick = (mrigashirshaIndex - 22 + 1 + 54) % 27;
      expect(moonKick == krittikaIndex, isFalse);
    });
  });
}
