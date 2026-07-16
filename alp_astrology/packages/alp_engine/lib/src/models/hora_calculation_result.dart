import 'hora_slot.dart';
import 'rise_set_times.dart';

/// Hora timetable for a Panchangam day.
class HoraCalculationResult {
  /// Creates [HoraCalculationResult].
  const HoraCalculationResult({
    required this.riseSet,
    required this.formula,
    required this.dayHoras,
    required this.nightHoras,
  });

  /// Underlying sunrise/sunset values.
  final RiseSetTimes riseSet;

  /// Applied formula id (`sunrise_to_sunrise` or `split_day_night`).
  final String formula;

  /// Daytime hora slots (12 for split formula; variable for 24h formula).
  final List<HoraSlot> dayHoras;

  /// Nighttime hora slots.
  final List<HoraSlot> nightHoras;
}
