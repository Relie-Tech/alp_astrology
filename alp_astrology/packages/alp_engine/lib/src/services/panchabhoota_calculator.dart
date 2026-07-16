import '../models/panchangam_timed_slot.dart';
import '../models/rise_set_times.dart';
import '../utils/panchabhoota_constants.dart';
import 'mukkuna_velai_calculator.dart';

/// Builds Panchabhoota Thatuvam slots by subdividing each Mukkuna Velai window.
class PanchabhootaCalculator {
  /// Creates [PanchabhootaCalculator].
  const PanchabhootaCalculator({
    MukkunaVelaiCalculator? mukkunaCalculator,
  }) : _mukkunaCalculator = mukkunaCalculator ?? const MukkunaVelaiCalculator();

  final MukkunaVelaiCalculator _mukkunaCalculator;

  /// Computes the Panchabhoota cycle for [date].
  PanchabhootaResult calculate({
    required DateTime date,
    required RiseSetTimes riseSet,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final mukkuna = _mukkunaCalculator.calculate(date: day, riseSet: riseSet);
    final startElement =
        PanchabhootaConstants.startElementByWeekday[day.weekday] ?? 0;

    final slots = <PanchangamTimedSlot>[];
    var serial = 0;

    for (final mukkunaSlot in mukkuna.slots) {
      final mukkunaDuration =
          mukkunaSlot.end.difference(mukkunaSlot.start).inMicroseconds;
      var cursor = mukkunaSlot.start;

      for (var elementOffset = 0;
          elementOffset < PanchabhootaConstants.elementKeys.length;
          elementOffset++) {
        final isLastElement =
            elementOffset == PanchabhootaConstants.elementKeys.length - 1;
        final elementIndex =
            (startElement + serial) % PanchabhootaConstants.elementKeys.length;
        final weight = PanchabhootaConstants.weightParts[elementOffset];
        final subDuration = Duration(
          microseconds: mukkunaDuration * weight ~/ 30,
        );
        final end = isLastElement ? mukkunaSlot.end : cursor.add(subDuration);
        serial++;

        slots.add(
          PanchangamTimedSlot(
            serial: serial,
            labelKey: PanchabhootaConstants.elementKeys[elementIndex],
            start: cursor,
            end: end,
          ),
        );
        cursor = end;
      }
    }

    return PanchabhootaResult(slots: slots);
  }
}
