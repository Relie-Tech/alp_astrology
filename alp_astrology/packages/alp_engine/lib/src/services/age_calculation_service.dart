import '../models/age_result.dart';

/// Calendar-exact elapsed age between two local [DateTime] values.
class AgeCalculationService {
  /// Creates [AgeCalculationService].
  const AgeCalculationService();

  /// Calculates elapsed age from [birthDateTime] to [currentDateTime].
  ///
  /// Uses calendar year/month/day arithmetic (including leap years and
  /// variable month lengths), then remaining clock hours/minutes/seconds.
  AgeResult calculate({
    required DateTime birthDateTime,
    required DateTime currentDateTime,
  }) {
    if (currentDateTime.isBefore(birthDateTime)) {
      throw ArgumentError.value(
        currentDateTime,
        'currentDateTime',
        'Must not be before birthDateTime.',
      );
    }

    var years = 0;
    while (true) {
      final next = _addCalendarMonths(birthDateTime, (years + 1) * 12);
      if (next.isAfter(currentDateTime)) {
        break;
      }
      years++;
    }

    var months = 0;
    while (true) {
      final next = _addCalendarMonths(
        birthDateTime,
        years * 12 + months + 1,
      );
      if (next.isAfter(currentDateTime)) {
        break;
      }
      months++;
    }

    var cursor = _addCalendarMonths(birthDateTime, years * 12 + months);

    var days = 0;
    while (true) {
      final next = cursor.add(const Duration(days: 1));
      if (next.isAfter(currentDateTime)) {
        break;
      }
      days++;
      cursor = next;
    }

    final remainderSeconds = currentDateTime.difference(cursor).inSeconds;
    final hours = remainderSeconds ~/ 3600;
    final minutes = (remainderSeconds % 3600) ~/ 60;
    final seconds = remainderSeconds % 60;

    return AgeResult(
      years: years,
      months: months,
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  /// Applies calendar age components to [birthDateTime].
  DateTime addAgeComponents({
    required DateTime birthDateTime,
    required AgeResult age,
  }) {
    var cursor = _addCalendarMonths(
      birthDateTime,
      age.years * 12 + age.months,
    );
    cursor = cursor.add(Duration(days: age.days));
    return cursor.add(
      Duration(
        hours: age.hours,
        minutes: age.minutes,
        seconds: age.seconds,
      ),
    );
  }

  /// Subtracts calendar age components from [dateTime].
  DateTime subtractAgeComponents({
    required DateTime dateTime,
    required AgeResult age,
  }) {
    var cursor = _addCalendarMonths(
      dateTime,
      -(age.years * 12 + age.months),
    );
    cursor = cursor.subtract(Duration(days: age.days));
    return cursor.subtract(
      Duration(
        hours: age.hours,
        minutes: age.minutes,
        seconds: age.seconds,
      ),
    );
  }

  /// Adds [months] calendar months to [date], preserving day-of-month
  /// with end-of-month clamping (e.g. Jan 31 → Feb 28/29).
  static DateTime _addCalendarMonths(DateTime date, int months) {
    var year = date.year;
    var month = date.month + months;

    while (month > 12) {
      month -= 12;
      year += 1;
    }
    while (month <= 0) {
      month += 12;
      year -= 1;
    }

    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;

    return DateTime(
      year,
      month,
      day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }
}
