import 'zodiac_sign.dart';

/// Sidereal Navamsa (D9) helpers.
class Navamsa {
  const Navamsa._();

  static const double signSpanDegrees = 30;
  static const double navamsaSpanDegrees = signSpanDegrees / 9;

  /// Resolves Navamsa sign name and number (1-12) from sidereal longitude.
  static ({String signName, int signNumber}) resolveFromLongitude(
    double longitude,
  ) {
    final normalized = _normalizeDegrees(longitude);
    final signIndex = (normalized / signSpanDegrees).floor() % 12;
    final degreesInSign = normalized % signSpanDegrees;
    final navamsaPart = (degreesInSign / navamsaSpanDegrees).floor().clamp(0, 8);
    final startSignIndex = _navamsaStartSignIndex(signIndex);
    final navamsaSignIndex = (startSignIndex + navamsaPart) % 12;

    return (
      signName: ZodiacSign.names[navamsaSignIndex],
      signNumber: navamsaSignIndex + 1,
    );
  }

  static int _navamsaStartSignIndex(int signIndex) {
    final mod = signIndex % 3;
    if (mod == 0) {
      // Chara: Mesha, Karka, Tula, Makara
      return signIndex;
    }
    if (mod == 1) {
      // Sthira: Vrishabha, Simha, Vrischika, Kumbha
      return (signIndex + 8) % 12;
    }
    // Dwiswabhava: Mithuna, Kanya, Dhanu, Meena
    return (signIndex + 4) % 12;
  }

  static double _normalizeDegrees(double degrees) {
    var normalized = degrees % 360;
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized;
  }
}
