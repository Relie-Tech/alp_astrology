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

  /// Nakshatra ruler for sidereal [longitude] (ALP pada anchor).
  static String nakshatraLordAtLongitude(double longitude) {
    final nakshatra = NakshatraResolver.resolve(longitude);
    return PanchangaConstants.nakshatraLord[nakshatra.name] ?? 'Moon';
  }
}
