/// Exact elapsed age broken into calendar and clock components.
class AgeResult {
  /// Creates [AgeResult].
  const AgeResult({
    required this.years,
    required this.months,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  /// Full calendar years elapsed.
  final int years;

  /// Calendar months after [years].
  final int months;

  /// Calendar days after [years] and [months].
  final int days;

  /// Clock hours after the calendar components.
  final int hours;

  /// Clock minutes after [hours].
  final int minutes;

  /// Clock seconds after [minutes].
  final int seconds;

  @override
  bool operator ==(Object other) {
    return other is AgeResult &&
        other.years == years &&
        other.months == months &&
        other.days == days &&
        other.hours == hours &&
        other.minutes == minutes &&
        other.seconds == seconds;
  }

  @override
  int get hashCode => Object.hash(
        years,
        months,
        days,
        hours,
        minutes,
        seconds,
      );

  @override
  String toString() {
    return 'AgeResult($years years, $months months, $days days, '
        '$hours hours, $minutes minutes, $seconds seconds)';
  }
}
