import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/alp_boundary_constants.dart';
import '../models/alp_boundary_config.dart';

/// Converts civil birth/event instants to UTC for ephemeris math and back to
/// the configured display timezone (for example IST / `Asia/Kolkata`).
abstract final class AlpTimezoneHandler {
  static bool _initialized = false;

  /// Loads IANA timezone database (idempotent).
  static void ensureInitialized() {
    if (_initialized) {
      return;
    }
    tzdata.initializeTimeZones();
    _initialized = true;
  }

  /// Interprets wall-clock components of [localMoment] in [timezoneId].
  static tz.TZDateTime toTzDateTime(DateTime localMoment, String timezoneId) {
    ensureInitialized();
    final location = tz.getLocation(timezoneId);
    return tz.TZDateTime(
      location,
      localMoment.year,
      localMoment.month,
      localMoment.day,
      localMoment.hour,
      localMoment.minute,
      localMoment.second,
      localMoment.millisecond,
      localMoment.microsecond,
    );
  }

  /// UTC instant for civil [localMoment] interpreted as IST wall-clock.
  static DateTime localToUtc(DateTime localMoment, [AlpBoundaryConfig? config]) {
    final timezoneId =
        config?.timezoneId ?? AlpBoundaryConstants.displayTimezoneId;
    return toTzDateTime(localMoment, timezoneId).toUtc();
  }

  /// IST civil wall-clock for a UTC [utcMoment] (display only).
  static DateTime utcToLocal(DateTime utcMoment, [AlpBoundaryConfig? config]) {
    ensureInitialized();
    final timezoneId =
        config?.timezoneId ?? AlpBoundaryConstants.displayTimezoneId;
    final location = tz.getLocation(timezoneId);
    final normalizedUtc = utcMoment.isUtc ? utcMoment : utcMoment.toUtc();
    final tzMoment = tz.TZDateTime.from(normalizedUtc, location);
    return DateTime(
      tzMoment.year,
      tzMoment.month,
      tzMoment.day,
      tzMoment.hour,
      tzMoment.minute,
      tzMoment.second,
      tzMoment.millisecond,
      tzMoment.microsecond,
    );
  }

  /// Elapsed seconds on the UTC timeline between IST civil instants.
  static int elapsedSecondsBetween({
    required DateTime birthLocal,
    required DateTime eventLocal,
    AlpBoundaryConfig? config,
  }) {
    final birthUtc = localToUtc(birthLocal, config);
    final eventUtc = localToUtc(eventLocal, config);
    return eventUtc.difference(birthUtc).inSeconds;
  }

  /// IST civil instant [elapsedSecondsFromBirth] after birth (UTC math).
  static DateTime localFromBirthUtcAnchor({
    required DateTime birthLocal,
    required int elapsedSecondsFromBirth,
    AlpBoundaryConfig? config,
  }) {
    final birthUtc = localToUtc(birthLocal, config);
    final targetUtc = birthUtc.add(Duration(seconds: elapsedSecondsFromBirth));
    return utcToLocal(targetUtc, config);
  }
}
