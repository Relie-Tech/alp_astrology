import '../models/panchangam_timed_slot.dart';
import '../models/rise_set_times.dart';
import '../utils/mukkuna_velai_constants.dart';

/// Builds sixteen Mukkuna Velai slots from sunrise to next sunrise.
class MukkunaVelaiCalculator {
  /// Creates [MukkunaVelaiCalculator].
  const MukkunaVelaiCalculator();

  /// Computes the Mukkuna Velai cycle for [date].
  MukkunaVelaiResult calculate({
    required DateTime date,
    required RiseSetTimes riseSet,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final slotDuration = _divideDuration(
      riseSet.nextSunrise.difference(riseSet.sunrise),
      MukkunaVelaiConstants.slotCount,
    );
    final startGuna =
        MukkunaVelaiConstants.startGunaByWeekday[day.weekday] ?? 0;

    final slots = <PanchangamTimedSlot>[];
    var cursor = riseSet.sunrise;

    for (var index = 0; index < MukkunaVelaiConstants.slotCount; index++) {
      final isLast = index == MukkunaVelaiConstants.slotCount - 1;
      final end = isLast ? riseSet.nextSunrise : cursor.add(slotDuration);
      final gunaIndex =
          (startGuna + index) % MukkunaVelaiConstants.gunaKeys.length;
      slots.add(
        PanchangamTimedSlot(
          serial: index + 1,
          labelKey: MukkunaVelaiConstants.gunaKeys[gunaIndex],
          start: cursor,
          end: end,
        ),
      );
      cursor = end;
    }

    return MukkunaVelaiResult(slots: slots);
  }

  static Duration _divideDuration(Duration duration, int parts) {
    return Duration(microseconds: duration.inMicroseconds ~/ parts);
  }
}
