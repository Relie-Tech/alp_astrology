import '../utils/nakshatra_resolver.dart';
import '../utils/panchanga_constants.dart';

/// Navagraha cycle for nested ALP dasha lord assignment (Vimshottari order).
abstract final class AlpDashaLordCycle {
  static const List<String> lords = <String>[
    'Ketu',
    'Venus',
    'Sun',
    'Moon',
    'Mars',
    'Rahu',
    'Jupiter',
    'Saturn',
    'Mercury',
  ];

  static int indexOf(String lord) {
    final index = lords.indexOf(lord);
    if (index < 0) {
      throw ArgumentError.value(lord, 'lord', 'Unknown ALP dasha lord.');
    }
    return index;
  }

  static String lordAtOffset(int startIndex, int offset) {
    return lords[(startIndex + offset) % lords.length];
  }

  /// Classical Rasi lords in zodiac sign order (Mesha 0 -> Meena 11).
  static const List<String> rasiLords = <String>[
    'Mars',     // 0: Mesha
    'Venus',    // 1: Vrishabha
    'Mercury',  // 2: Mithuna
    'Moon',     // 3: Karka
    'Sun',      // 4: Simha
    'Mercury',  // 5: Kanya
    'Venus',    // 6: Tula
    'Mars',     // 7: Vrischika
    'Jupiter',  // 8: Dhanu
    'Saturn',   // 9: Makara
    'Saturn',   // 10: Kumbha
    'Jupiter',  // 11: Meena
  ];

  static String rasiLordForIndex(int rasiIndex) {
    return rasiLords[(rasiIndex % 12 + 12) % 12];
  }

  static String rasiLordAtLongitude(double longitude) {
    final index = (longitude % 360 / 30).floor() % 12;
    return rasiLordForIndex(index);
  }

  /// Nakshatra ruler for sidereal [longitude] (ALP pada anchor).
  static String nakshatraLordAtLongitude(double longitude) {
    final nakshatra = NakshatraResolver.resolve(longitude);
    return PanchangaConstants.nakshatraLord[nakshatra.name] ?? 'Moon';
  }
}
