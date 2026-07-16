/// ARP (Akshaya Rasi Point) calculation output.
class ArpResult {
  /// Creates an immutable [ArpResult].
  const ArpResult({
    required this.birthMoonLongitude,
    required this.progressionLongitude,
    required this.arpLongitude,
    required this.nakshatra,
    required this.pada,
    required this.rasi,
  });

  /// Sidereal moon longitude at birth.
  final double birthMoonLongitude;

  /// Age progression arc in decimal degrees.
  final double progressionLongitude;

  /// Normalized ARP longitude: birth moon + Vimshottari progression in [0, 360).
  final double arpLongitude;

  /// Nakshatra name at [arpLongitude].
  final String nakshatra;

  /// Pada (1–4) at [arpLongitude].
  final int pada;

  /// Rasi (sidereal sign) at [arpLongitude].
  final String rasi;

  @override
  bool operator ==(Object other) {
    return other is ArpResult &&
        other.birthMoonLongitude == birthMoonLongitude &&
        other.progressionLongitude == progressionLongitude &&
        other.arpLongitude == arpLongitude &&
        other.nakshatra == nakshatra &&
        other.pada == pada &&
        other.rasi == rasi;
  }

  @override
  int get hashCode => Object.hash(
        birthMoonLongitude,
        progressionLongitude,
        arpLongitude,
        nakshatra,
        pada,
        rasi,
      );

  @override
  String toString() {
    return 'ArpResult('
        'moon=$birthMoonLongitude, '
        'progression=$progressionLongitude, '
        'arp=$arpLongitude, '
        '$rasi / $nakshatra pada $pada)';
  }
}
