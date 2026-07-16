/// Calendar-age ALP progression snapshot at a single event instant.
class AlpProgressionResult {
  /// Creates [AlpProgressionResult].
  const AlpProgressionResult({
    required this.birthLagnaLongitude,
    required this.birthDateTime,
    required this.eventLocalDateTime,
    required this.elapsedSeconds,
    required this.alpCurrentLongitude,
    required this.progressionDegrees,
  });

  /// User-supplied birth lagna (degrees, 0–360). Immutable source of truth.
  final double birthLagnaLongitude;

  /// Birth civil datetime (IST wall clock).
  final DateTime birthDateTime;

  /// Event civil datetime (IST wall clock).
  final DateTime eventLocalDateTime;

  /// UTC-anchored elapsed seconds from birth to event.
  final int elapsedSeconds;

  /// ALP sidereal longitude at [eventLocalDateTime].
  final double alpCurrentLongitude;

  /// Cumulative progression degrees from birth through the event.
  final double progressionDegrees;
}
