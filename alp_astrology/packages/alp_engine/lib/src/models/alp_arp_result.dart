/// Active ARP (Akshaya Rasi Point) at an event instant.
class AlpArpResult {
  /// Creates [AlpArpResult].
  const AlpArpResult({
    required this.birthMoonLongitude,
    required this.progressionLongitude,
    required this.arpLongitude,
  });

  /// Sidereal Moon longitude at birth (degrees, [0°, 360°)).
  final double birthMoonLongitude;

  /// Vimshottari-scaled progression arc from birth (degrees).
  final double progressionLongitude;

  /// Sidereal ARP longitude (degrees, [0°, 360°)).
  final double arpLongitude;
}
