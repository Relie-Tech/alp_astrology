/// One 360-day pada slot inside a 3,600-day birth-rashi epoch.
class AlpRashiPadaWindow {
  /// Creates [AlpRashiPadaWindow].
  const AlpRashiPadaWindow({
    required this.padaIndexInRashi,
    required this.globalPadaIndex,
    required this.startTime,
    required this.endTime,
    required this.startLongitude,
    required this.endLongitude,
    required this.isActiveAtBirth,
  });

  /// Zero-based pada index inside the birth rashi (0–8).
  final int padaIndexInRashi;

  /// Zero-based pada index around the zodiac (0–107).
  final int globalPadaIndex;

  /// Calendar instant when this pada began.
  final DateTime startTime;

  /// Calendar instant when this pada ends.
  final DateTime endTime;

  /// Sidereal longitude at pada start (degrees).
  final double startLongitude;

  /// Sidereal longitude at pada end (degrees).
  final double endLongitude;

  /// Whether birth falls inside this pada window.
  final bool isActiveAtBirth;
}
