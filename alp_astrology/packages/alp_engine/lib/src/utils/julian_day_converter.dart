/// Pure-Dart Julian Day (UT) ↔ local civil time helpers.
///
/// Used when Swiss Ephemeris native bindings are unavailable (e.g. unit tests).
/// Production code prefers [SwissEphemerisService] UTC conversion.
abstract final class JulianDayConverter {
  /// Unix epoch as Julian day (1970-01-01 00:00:00 UTC).
  static const double unixEpochJulianDay = 2440587.5;

  /// Seconds per Julian day.
  static const double secondsPerDay = 86400.0;

  /// Julian day (UT) from UTC [moment].
  static double julianDayUtFromUtc(DateTime utc) {
    final micros = utc.isUtc
        ? utc.microsecondsSinceEpoch
        : utc.toUtc().microsecondsSinceEpoch;
    return unixEpochJulianDay + (micros / 1000000.0) / secondsPerDay;
  }

  /// Julian day (UT) from local civil [moment] and [timezoneOffsetHours].
  static double julianDayUtFromLocal({
    required DateTime localMoment,
    required double timezoneOffsetHours,
  }) {
    final utc = localMoment.subtract(
      Duration(minutes: (timezoneOffsetHours * 60).round()),
    );
    return julianDayUtFromUtc(utc);
  }

  /// UTC instant from Julian day (UT).
  static DateTime utcFromJulianDayUt(double julianDayUt) {
    final microsSinceUnixEpoch =
        ((julianDayUt - unixEpochJulianDay) * secondsPerDay * 1000000)
            .round();
    return DateTime.fromMicrosecondsSinceEpoch(microsSinceUnixEpoch, isUtc: true);
  }

  /// Local civil instant from Julian day (UT) and [timezoneOffsetHours].
  static DateTime localFromJulianDayUt({
    required double julianDayUt,
    required double timezoneOffsetHours,
  }) {
    final utc = utcFromJulianDayUt(julianDayUt);
    final shifted = utc.add(
      Duration(minutes: (timezoneOffsetHours * 60).round()),
    );
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
      shifted.millisecond,
      shifted.microsecond,
    );
  }
}
