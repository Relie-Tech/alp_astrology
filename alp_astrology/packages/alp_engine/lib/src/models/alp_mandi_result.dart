/// Result of Mandi (மாந்தி / Gulika) calculation.
class AlpMandiResult {
  /// Creates [AlpMandiResult].
  const AlpMandiResult({
    required this.mandiDateTime,
    required this.mandiLongitude,
    required this.isDayBirth,
    required this.ghatikas,
  });

  /// Local moment when Mandi rises.
  final DateTime mandiDateTime;

  /// Sidereal longitude of Mandi in degrees ([0°, 360°)).
  final double mandiLongitude;

  /// Whether birth was diurnal (between sunrise and sunset).
  final bool isDayBirth;

  /// Ghatikas (out of 30) for the weekday.
  final double ghatikas;
}

