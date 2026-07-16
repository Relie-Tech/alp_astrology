/// Sidereal nakshatra helpers derived from Moon longitude.
class Nakshatra {
  const Nakshatra._();

  static const double spanDegrees = 360 / 27;
  static const double padaSpanDegrees = spanDegrees / 4;

  static const List<String> names = <String>[
    'Ashwini',
    'Bharani',
    'Krittika',
    'Rohini',
    'Mrigashira',
    'Ardra',
    'Punarvasu',
    'Pushya',
    'Ashlesha',
    'Magha',
    'Purva Phalguni',
    'Uttara Phalguni',
    'Hasta',
    'Chitra',
    'Swati',
    'Vishakha',
    'Anuradha',
    'Jyeshtha',
    'Mula',
    'Purva Ashadha',
    'Uttara Ashadha',
    'Shravana',
    'Dhanishta',
    'Shatabhisha',
    'Purva Bhadrapada',
    'Uttara Bhadrapada',
    'Revati',
  ];

  /// Resolves nakshatra name and pada from sidereal Moon longitude.
  static ({String name, int pada}) resolveFromMoonLongitude(double moonLongitude) {
    final normalized = _normalizeDegrees(moonLongitude);
    final index = (normalized / spanDegrees).floor() % names.length;
    final offsetInNakshatra = normalized - (index * spanDegrees);
    final pada = (offsetInNakshatra / padaSpanDegrees).floor().clamp(0, 3) + 1;

    return (name: names[index], pada: pada);
  }

  static double _normalizeDegrees(double degrees) {
    var normalized = degrees % 360;
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized;
  }
}
