import 'package:sweph/sweph.dart';

import '../models/alp_calibration.dart';
import '../models/alp_mandi_result.dart';
import '../models/ephemeris_birth_input.dart';
import '../utils/angle_utils.dart';
import '../utils/sidereal_longitude_calibrator.dart';
import 'sunrise_service.dart';
import 'swiss_ephemeris_service.dart';

/// Computes Mandi (மாந்தி / Gulika) rising moment and sidereal longitude.
///
/// Traditional Tamil / South Indian astrological rules:
/// - A day (diurnal) or night (nocturnal) period is 30 Ghatikas (Nazhigais).
/// - Day Ghatikas: Sun 26, Mon 22, Tue 18, Wed 14, Thu 10, Fri 6, Sat 2.
/// - Night Ghatikas: Sun 10, Mon 6, Tue 2, Wed 26, Thu 22, Fri 18, Sat 14.
/// - At the rising moment of Mandi, the Ascendant (Lagna) is the Mandi Sphutam.
class AlpMandiEngine {
  /// Creates [AlpMandiEngine].
  const AlpMandiEngine();

  /// Daytime Mandi ghatikas (out of 30).
  static const Map<int, double> dayGhatikas = {
    DateTime.sunday: 26.0,
    DateTime.monday: 22.0,
    DateTime.tuesday: 18.0,
    DateTime.wednesday: 14.0,
    DateTime.thursday: 10.0,
    DateTime.friday: 6.0,
    DateTime.saturday: 2.0,
  };

  /// Nighttime Mandi ghatikas (out of 30).
  static const Map<int, double> nightGhatikas = {
    DateTime.sunday: 10.0,
    DateTime.monday: 6.0,
    DateTime.tuesday: 2.0,
    DateTime.wednesday: 26.0,
    DateTime.thursday: 22.0,
    DateTime.friday: 18.0,
    DateTime.saturday: 14.0,
  };

  /// Resolves the exact local [DateTime] of Mandi rising.
  static DateTime calculateMandiRisingTime({
    required DateTime birthDateTime,
    required DateTime sunrise,
    required DateTime sunset,
    required DateTime nextSunrise,
    DateTime? prevSunset,
  }) {
    if (!birthDateTime.isBefore(sunrise) && birthDateTime.isBefore(sunset)) {
      // Day birth
      final weekday = birthDateTime.weekday;
      final ghatika = dayGhatikas[weekday] ?? 10.0;
      final dayDurationMicros = sunset.difference(sunrise).inMicroseconds;
      final offsetMicros = (dayDurationMicros * (ghatika / 30.0)).round();
      return sunrise.add(Duration(microseconds: offsetMicros));
    } else if (birthDateTime.isBefore(sunrise)) {
      // Birth after midnight but before sunrise: belongs to previous astrological night.
      final effectivePrevSunset =
          prevSunset ?? sunrise.subtract(const Duration(hours: 12));
      final nightDurationMicros =
          sunrise.difference(effectivePrevSunset).inMicroseconds;
      final prevWeekday =
          birthDateTime.subtract(const Duration(days: 1)).weekday;
      final ghatika = nightGhatikas[prevWeekday] ?? 10.0;
      final offsetMicros = (nightDurationMicros * (ghatika / 30.0)).round();
      return effectivePrevSunset.add(Duration(microseconds: offsetMicros));
    } else {
      // Birth after sunset but before midnight: belongs to current astrological night.
      final weekday = birthDateTime.weekday;
      final ghatika = nightGhatikas[weekday] ?? 10.0;
      final nightDurationMicros = nextSunrise.difference(sunset).inMicroseconds;
      final offsetMicros = (nightDurationMicros * (ghatika / 30.0)).round();
      return sunset.add(Duration(microseconds: offsetMicros));
    }
  }

  /// Calculates Mandi rising moment and sidereal longitude using Swiss Ephemeris.
  Future<AlpMandiResult> calculate({
    required DateTime birthDateTime,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    required SwissEphemerisService ephemerisService,
    SunriseService? sunriseService,
    Hsys houseSystem = Hsys.S,
    SiderealMode? siderealMode,
    String timezone = 'Asia/Kolkata',
    AlpSiderealCalibration calibration =
        AlpSiderealCalibration.inventorLahiriParity,
  }) async {
    final sunriseSvc = sunriseService ?? SunriseService(ephemerisService);
    final day = DateTime(birthDateTime.year, birthDateTime.month, birthDateTime.day);

    final riseSet = await sunriseSvc.calculate(
      date: day,
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: timezoneOffsetHours,
    );

    DateTime? prevSunset;
    if (birthDateTime.isBefore(riseSet.sunrise)) {
      final prevDay = day.subtract(const Duration(days: 1));
      final prevRiseSet = await sunriseSvc.calculate(
        date: prevDay,
        latitude: latitude,
        longitude: longitude,
        timezoneOffsetHours: timezoneOffsetHours,
      );
      prevSunset = prevRiseSet.sunset;
    }

    final isDay = !birthDateTime.isBefore(riseSet.sunrise) &&
        birthDateTime.isBefore(riseSet.sunset);
    final weekday = isDay
        ? birthDateTime.weekday
        : (birthDateTime.isBefore(riseSet.sunrise)
            ? birthDateTime.subtract(const Duration(days: 1)).weekday
            : birthDateTime.weekday);
    final ghatikas = isDay
        ? (dayGhatikas[weekday] ?? 10.0)
        : (nightGhatikas[weekday] ?? 10.0);

    final mandiDateTime = calculateMandiRisingTime(
      birthDateTime: birthDateTime,
      sunrise: riseSet.sunrise,
      sunset: riseSet.sunset,
      nextSunrise: riseSet.nextSunrise,
      prevSunset: prevSunset,
    );

    final ephemerisInput = EphemerisBirthInput(
      dateOfBirth: DateTime(
        mandiDateTime.year,
        mandiDateTime.month,
        mandiDateTime.day,
      ),
      timeOfBirthHour: mandiDateTime.hour,
      timeOfBirthMinute: mandiDateTime.minute,
      timeOfBirthSecond: mandiDateTime.second,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      timezoneOffsetHours: timezoneOffsetHours,
    );

    await ephemerisService.initialize(
      siderealMode: siderealMode ?? ephemerisService.activeSiderealMode,
    );
    if (siderealMode != null) {
      ephemerisService.applySiderealMode(siderealMode);
    }

    final rawAscendant = await ephemerisService.getSiderealAscendantLongitude(
      ephemerisInput,
      houseSystem: houseSystem,
    );

    final calibratedLongitude = SiderealLongitudeCalibrator.apply(
      rawAscendant,
      calibration: calibration,
    );

    return AlpMandiResult(
      mandiDateTime: mandiDateTime,
      mandiLongitude: AngleUtils.normalizeLongitude(calibratedLongitude),
      isDayBirth: isDay,
      ghatikas: ghatikas,
    );
  }
}

