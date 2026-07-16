/// Calendar-accurate ALP duration broken into days, hours, minutes, seconds.
class AlpDurationBreakdown {
  /// Creates [AlpDurationBreakdown].
  const AlpDurationBreakdown({
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  /// Whole days component.
  final int days;

  /// Hours component (0–23).
  final int hours;

  /// Minutes component (0–59).
  final int minutes;

  /// Seconds component (0–59).
  final int seconds;

  /// Converts this breakdown to a [Duration].
  Duration toDuration() {
    return Duration(
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  /// Total elapsed seconds represented by this breakdown.
  int get totalSeconds =>
      days * 86400 + hours * 3600 + minutes * 60 + seconds;

  /// Total microseconds represented by this breakdown.
  int get totalMicroseconds => totalSeconds * 1000000;

  /// Builds a breakdown from a non-negative second count.
  factory AlpDurationBreakdown.fromTotalSeconds(int totalSeconds) {
    return AlpDurationBreakdown.fromMicroseconds(totalSeconds * 1000000);
  }

  /// Builds a breakdown from a non-negative microsecond count.
  factory AlpDurationBreakdown.fromMicroseconds(int totalMicroseconds) {
    if (totalMicroseconds < 0) {
      throw ArgumentError.value(
        totalMicroseconds,
        'totalMicroseconds',
        'Must not be negative.',
      );
    }

    final totalSeconds = totalMicroseconds ~/ 1000000;
    var remainder = totalSeconds;
    final days = remainder ~/ 86400;
    remainder %= 86400;
    final hours = remainder ~/ 3600;
    remainder %= 3600;
    final minutes = remainder ~/ 60;
    final seconds = remainder % 60;

    return AlpDurationBreakdown(
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  /// Subtracts this duration from [moment] (past boundary).
  DateTime subtractFrom(DateTime moment) => moment.subtract(toDuration());

  /// Subtracts exact microsecond offset from [moment].
  DateTime subtractMicrosecondsFrom(DateTime moment) {
    return moment.subtract(Duration(microseconds: totalMicroseconds));
  }

  /// Adds this duration to [moment] (future boundary).
  DateTime addTo(DateTime moment) => moment.add(toDuration());

  /// Adds exact microsecond offset to [moment].
  DateTime addMicrosecondsTo(DateTime moment) {
    return moment.add(Duration(microseconds: totalMicroseconds));
  }

  @override
  String toString() =>
      '${days}d ${hours}h ${minutes}m ${seconds}s';

  @override
  bool operator ==(Object other) {
    return other is AlpDurationBreakdown &&
        other.days == days &&
        other.hours == hours &&
        other.minutes == minutes &&
        other.seconds == seconds;
  }

  @override
  int get hashCode => Object.hash(days, hours, minutes, seconds);
}
