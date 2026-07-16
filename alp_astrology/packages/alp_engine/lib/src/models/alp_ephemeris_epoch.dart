/// Astronomical anchor for ALP ephemeris boundary search.
///
/// Boundary crossings are resolved on the Julian Day (UT) axis from this epoch.
/// [epochLocalDateTime] anchors inventor calendar-age progression (3°/year) at
/// each JD probe — never flat day-block offsets from birth.
class AlpEphemerisEpoch {
  /// Creates [AlpEphemerisEpoch].
  const AlpEphemerisEpoch({
    required this.epochJulianDayUt,
    required this.epochAlpLagnaLongitude,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffsetHours,
    this.epochLocalDateTime,
  });

  /// Julian day (UT) of the base epoch instant.
  final double epochJulianDayUt;

  /// Sidereal ALP lagna at [epochJulianDayUt] (degrees, Lahiri).
  final double epochAlpLagnaLongitude;

  /// Observer latitude (degrees).
  final double latitude;

  /// Observer longitude (degrees, east positive).
  final double longitude;

  /// Local timezone offset from UTC in hours.
  final double timezoneOffsetHours;

  /// Local civil time at the epoch (display only; not used in JD search math).
  final DateTime? epochLocalDateTime;
}
