import 'package:alp_engine/alp_engine.dart';

/// Helpers for highlighting active Panchangam time windows.
abstract final class PanchangamTimingUtils {
  /// Strip timezone flag; keep civil date/time components only.
  static DateTime wallClock(DateTime value) {
    return HoraCalculator.wallClock(value);
  }

  /// Local wall-clock time at [timezoneOffsetHours] (e.g. 5.5 for IST).
  static DateTime locationNow(
    double timezoneOffsetHours, {
    DateTime? reference,
  }) {
    final source = reference ?? DateTime.now();
    final utc = source.toUtc();
    final shifted = utc.add(
      Duration(minutes: (timezoneOffsetHours * 60).round()),
    );
    return wallClock(shifted);
  }

  @Deprecated('Use locationNow')
  static DateTime nowAtOffset(
    double timezoneOffsetHours, {
    DateTime? reference,
  }) =>
      locationNow(timezoneOffsetHours, reference: reference);

  static bool isSelectedDayToday(DateTime selectedDate) {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  static RiseSetTimes wallClockRiseSet(RiseSetTimes riseSet) {
    return RiseSetTimes(
      sunrise: wallClock(riseSet.sunrise),
      sunset: wallClock(riseSet.sunset),
      nextSunrise: wallClock(riseSet.nextSunrise),
    );
  }

  static bool isWithinPanchangamDay({
    required DateTime moment,
    required RiseSetTimes riseSet,
  }) {
    final now = wallClock(moment);
    final normalized = wallClockRiseSet(riseSet);
    return !now.isBefore(normalized.sunrise) &&
        now.isBefore(normalized.nextSunrise);
  }

  static bool isNowInRange({
    required DateTime start,
    required DateTime end,
    required DateTime now,
  }) {
    final probe = wallClock(now);
    final from = wallClock(start);
    final to = wallClock(end);
    return !probe.isBefore(from) && probe.isBefore(to);
  }

  /// Active inauspicious / muhurta window on the selected calendar day.
  static bool isActiveSlot({
    required DateTime selectedDate,
    required DateTime start,
    required DateTime end,
    required double timezoneOffsetHours,
    DateTime? referenceNow,
  }) {
    final now = locationNow(timezoneOffsetHours, reference: referenceNow);
    final selectedDay = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final nowDay = DateTime(now.year, now.month, now.day);
    if (selectedDay != nowDay) {
      return false;
    }
    return isNowInRange(start: start, end: end, now: now);
  }

  /// Current hora slot for [result], if [referenceNow] falls in this panchangam day.
  static HoraSlot? activeHora({
    required HoraCalculationResult result,
    required RiseSetTimes riseSet,
    required double timezoneOffsetHours,
    DateTime? referenceNow,
  }) {
    final now = locationNow(timezoneOffsetHours, reference: referenceNow);
    if (!isWithinPanchangamDay(moment: now, riseSet: riseSet)) {
      return null;
    }
    return HoraCalculator.slotAt(result: result, time: now);
  }

  /// Whether [slot] is the current hora for this panchangam day.
  static bool isActiveHoraSlot({
    required HoraCalculationResult result,
    required RiseSetTimes riseSet,
    required HoraSlot slot,
    required double timezoneOffsetHours,
    DateTime? referenceNow,
  }) {
    final active = activeHora(
      result: result,
      riseSet: riseSet,
      timezoneOffsetHours: timezoneOffsetHours,
      referenceNow: referenceNow,
    );
    if (active == null) {
      return false;
    }
    return wallClock(active.start) == wallClock(slot.start) &&
        wallClock(active.end) == wallClock(slot.end) &&
        active.lord == slot.lord;
  }

  static String activeNowLabel({required bool isEnglish}) {
    return isEnglish ? 'Now' : 'இப்போது';
  }
}
