import '../models/hora_calculation_result.dart';
import '../models/hora_slot.dart';
import '../models/rise_set_times.dart';

/// Traditional hora timetable from sunrise/sunset boundaries.
class HoraCalculator {
  /// Creates [HoraCalculator].
  const HoraCalculator();

  /// Chaldean hora lord sequence.
  static const List<String> lords = <String>[
    'Sun',
    'Venus',
    'Mercury',
    'Moon',
    'Saturn',
    'Jupiter',
    'Mars',
  ];

  /// Builds hora slots for [date] using [formula].
  HoraCalculationResult calculate({
    required DateTime date,
    required RiseSetTimes riseSet,
    required String formula,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final startLordIndex = _weekdayLordIndex(day);

    if (formula == 'split_day_night') {
      return _splitDayNight(
        riseSet: riseSet,
        startLordIndex: startLordIndex,
        formula: formula,
      );
    }

    return _sunriseToSunrise(
      riseSet: riseSet,
      startLordIndex: startLordIndex,
      formula: formula,
    );
  }

  HoraCalculationResult _splitDayNight({
    required RiseSetTimes riseSet,
    required int startLordIndex,
    required String formula,
  }) {
    final dayDuration = _divideDuration(
      riseSet.sunset.difference(riseSet.sunrise),
      12,
    );
    final nightDuration = _divideDuration(
      riseSet.nextSunrise.difference(riseSet.sunset),
      12,
    );

    final dayHoras = _buildSlots(
      count: 12,
      start: riseSet.sunrise,
      slotDuration: dayDuration,
      startLordIndex: startLordIndex,
      isDay: true,
    );

    final nightHoras = _buildSlots(
      count: 12,
      start: riseSet.sunset,
      slotDuration: nightDuration,
      startLordIndex: startLordIndex + 12,
      isDay: false,
    );

    return HoraCalculationResult(
      riseSet: riseSet,
      formula: formula,
      dayHoras: dayHoras,
      nightHoras: nightHoras,
    );
  }

  HoraCalculationResult _sunriseToSunrise({
    required RiseSetTimes riseSet,
    required int startLordIndex,
    required String formula,
  }) {
    final slotDuration = _divideDuration(
      riseSet.nextSunrise.difference(riseSet.sunrise),
      24,
    );

    final allSlots = _buildSlots(
      count: 24,
      start: riseSet.sunrise,
      slotDuration: slotDuration,
      startLordIndex: startLordIndex,
      isDay: true,
    );

    final dayHoras = <HoraSlot>[];
    final nightHoras = <HoraSlot>[];
    var dayNumber = 0;
    var nightNumber = 0;

    for (final slot in allSlots) {
      if (!slot.end.isAfter(riseSet.sunset)) {
        dayNumber++;
        dayHoras.add(
          HoraSlot(
            number: dayNumber,
            lord: slot.lord,
            start: slot.start,
            end: slot.end,
            isDay: true,
          ),
        );
      } else if (!slot.start.isBefore(riseSet.sunset)) {
        nightNumber++;
        nightHoras.add(
          HoraSlot(
            number: nightNumber,
            lord: slot.lord,
            start: slot.start,
            end: slot.end,
            isDay: false,
          ),
        );
      } else {
        dayNumber++;
        dayHoras.add(
          HoraSlot(
            number: dayNumber,
            lord: slot.lord,
            start: slot.start,
            end: riseSet.sunset,
            isDay: true,
          ),
        );
        nightNumber++;
        nightHoras.add(
          HoraSlot(
            number: nightNumber,
            lord: slot.lord,
            start: riseSet.sunset,
            end: slot.end,
            isDay: false,
          ),
        );
      }
    }

    return HoraCalculationResult(
      riseSet: riseSet,
      formula: formula,
      dayHoras: dayHoras,
      nightHoras: nightHoras,
    );
  }

  List<HoraSlot> _buildSlots({
    required int count,
    required DateTime start,
    required Duration slotDuration,
    required int startLordIndex,
    required bool isDay,
  }) {
    final slots = <HoraSlot>[];
    var cursor = start;

    for (var index = 0; index < count; index++) {
      final end = cursor.add(slotDuration);
      slots.add(
        HoraSlot(
          number: index + 1,
          lord: lords[(startLordIndex + index) % lords.length],
          start: cursor,
          end: end,
          isDay: isDay,
        ),
      );
      cursor = end;
    }

    return slots;
  }

  static Duration _divideDuration(Duration duration, int parts) {
    return Duration(microseconds: duration.inMicroseconds ~/ parts);
  }

  static int _weekdayLordIndex(DateTime date) {
    switch (date.weekday) {
      case DateTime.sunday:
        return 0;
      case DateTime.monday:
        return 3;
      case DateTime.tuesday:
        return 6;
      case DateTime.wednesday:
        return 2;
      case DateTime.thursday:
        return 5;
      case DateTime.friday:
        return 1;
      case DateTime.saturday:
        return 4;
      default:
        return 0;
    }
  }

  /// All hora slots for [result] sorted by start time.
  static List<HoraSlot> allSlots(HoraCalculationResult result) {
    final slots = <HoraSlot>[
      ...result.dayHoras,
      ...result.nightHoras,
    ]..sort((a, b) => a.start.compareTo(b.start));
    return slots;
  }

  /// Hora slot active at [time], if any.
  static HoraSlot? slotAt({
    required HoraCalculationResult result,
    required DateTime time,
  }) {
    final probe = wallClock(time);
    for (final slot in allSlots(result)) {
      final start = wallClock(slot.start);
      final end = wallClock(slot.end);
      if (!probe.isBefore(start) && probe.isBefore(end)) {
        return slot;
      }
    }
    return null;
  }

  /// Strip timezone flag; keep civil date/time components only.
  static DateTime wallClock(DateTime value) {
    return DateTime(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }
}
