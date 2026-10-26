import 'package:sweph/sweph.dart';

import '../models/rise_set_times.dart';
import 'swiss_ephemeris_service.dart';

/// Swiss Ephemeris rise/set times for Panchangam and Hora.
class SunriseService {
  /// Creates [SunriseService].
  SunriseService(this._ephemeris);

  final SwissEphemerisService _ephemeris;
  final Map<String, RiseSetTimes> _riseSetCache = {};

  static const double _atmospherePressureHpa = 1013.25;
  static const double _atmosphereTemperatureC = 15;

  /// Computes local sunrise, sunset, and next sunrise for [date].
  Future<RiseSetTimes> calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    String sunriseMethod = 'tip',
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final cacheKey =
        '${day.year}-${day.month}-${day.day}:${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}:$sunriseMethod';
    final cached = _riseSetCache[cacheKey];
    if (cached != null) {
      return cached;
    }

    await _ephemeris.initialize();

    final geoPos = GeoPosition(longitude, latitude);
    final discFlag = _discFlag(sunriseMethod);

    final searchStartUtc = _toUtc(
      DateTime(day.year, day.month, day.day).subtract(const Duration(hours: 6)),
      timezoneOffsetHours,
    );
    var startJd = _julianDayUtc(searchStartUtc);

    var sunriseJd = await _nextEventJd(
      startJd: startJd,
      body: HeavenlyBody.SE_SUN,
      event: RiseSetTransitFlag.SE_CALC_RISE,
      geoPos: geoPos,
      discFlag: discFlag,
    );
    if (sunriseJd == null) {
      throw StateError('Sunrise not found for $day at ($latitude, $longitude).');
    }

    var sunrise = _localFromJulian(sunriseJd, timezoneOffsetHours);
    if (!_isSameCalendarDay(sunrise, day)) {
      final correctedSunriseJd = await _nextEventJd(
        startJd: sunriseJd,
        body: HeavenlyBody.SE_SUN,
        event: RiseSetTransitFlag.SE_CALC_RISE,
        geoPos: geoPos,
        discFlag: discFlag,
      );
      if (correctedSunriseJd == null) {
        throw StateError('Sunrise not found for $day at ($latitude, $longitude).');
      }
      sunriseJd = correctedSunriseJd;
      sunrise = _localFromJulian(sunriseJd, timezoneOffsetHours);
    }

    final sunsetJd = await _nextEventJd(
      startJd: sunriseJd,
      body: HeavenlyBody.SE_SUN,
      event: RiseSetTransitFlag.SE_CALC_SET,
      geoPos: geoPos,
      discFlag: discFlag,
    );
    if (sunsetJd == null) {
      throw StateError('Sunset not found for $day at ($latitude, $longitude).');
    }
    final sunset = _localFromJulian(sunsetJd, timezoneOffsetHours);

    final nextSunriseJd = await _nextEventJd(
      startJd: sunsetJd,
      body: HeavenlyBody.SE_SUN,
      event: RiseSetTransitFlag.SE_CALC_RISE,
      geoPos: geoPos,
      discFlag: discFlag,
    );
    if (nextSunriseJd == null) {
      throw StateError('Next sunrise not found after $day at ($latitude, $longitude).');
    }
    final nextSunrise = _localFromJulian(nextSunriseJd, timezoneOffsetHours);

    final result = RiseSetTimes(
      sunrise: sunrise,
      sunset: sunset,
      nextSunrise: nextSunrise,
    );
    _riseSetCache[cacheKey] = result;
    return result;
  }

  Future<double?> _nextEventJd({
    required double startJd,
    required HeavenlyBody body,
    required RiseSetTransitFlag event,
    required GeoPosition geoPos,
    required RiseSetTransitFlag discFlag,
  }) async {
    final rsmi = event | discFlag;
    return Sweph.swe_rise_trans(
      startJd,
      body,
      SwephFlag.SEFLG_MOSEPH,
      rsmi,
      geoPos,
      _atmospherePressureHpa,
      _atmosphereTemperatureC,
    );
  }

  static RiseSetTransitFlag _discFlag(String sunriseMethod) {
    switch (sunriseMethod) {
      case 'center':
        return RiseSetTransitFlag.SE_BIT_DISC_CENTER;
      case 'bottom':
        return RiseSetTransitFlag.SE_BIT_DISC_BOTTOM;
      case 'tip':
      default:
        return RiseSetTransitFlag(0);
    }
  }

  static double _julianDayUtc(DateTime utc) {
    final julianDays = Sweph.swe_utc_to_jd(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second + utc.millisecond / 1000.0,
      CalendarType.SE_GREG_CAL,
    );
    return julianDays[1];
  }

  static DateTime _toUtc(DateTime local, double timezoneOffsetHours) {
    final offsetMinutes = (timezoneOffsetHours * 60).round();
    return local.subtract(Duration(minutes: offsetMinutes));
  }

  static DateTime _localFromJulian(double julianDay, double timezoneOffsetHours) {
    final utc = Sweph.swe_revjul(julianDay, CalendarType.SE_GREG_CAL);
    final offsetMinutes = (timezoneOffsetHours * 60).round();
    final shifted = utc.add(Duration(minutes: offsetMinutes));
    // Naive wall-clock at the location (not UTC-tagged) for stable comparisons.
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

  static bool _isSameCalendarDay(DateTime value, DateTime day) {
    return value.year == day.year &&
        value.month == day.month &&
        value.day == day.day;
  }
}
