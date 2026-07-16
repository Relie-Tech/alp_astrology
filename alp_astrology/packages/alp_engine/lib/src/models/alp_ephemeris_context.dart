/// Birth anchor and optional location for ALP ephemeris boundary search.
class AlpEphemerisContext {
  /// Creates [AlpEphemerisContext].
  const AlpEphemerisContext({
    required this.birthDateTime,
    required this.birthLagnaLongitude,
    this.latitude,
    this.longitude,
    this.timezoneOffsetHours,
  });

  /// Local birth instant (ALP progression anchor).
  final DateTime birthDateTime;

  /// Sidereal birth lagna in degrees (typically from Swiss Ephemeris houses).
  final double birthLagnaLongitude;

  /// Birth latitude for Swiss Ephemeris house calculations.
  final double? latitude;

  /// Birth longitude for Swiss Ephemeris house calculations.
  final double? longitude;

  /// UTC offset in hours for ephemeris UTC conversion.
  final double? timezoneOffsetHours;

  /// Whether [latitude] and [longitude] are available for Swiss Ephemeris.
  bool get hasLocation => latitude != null && longitude != null;
}
