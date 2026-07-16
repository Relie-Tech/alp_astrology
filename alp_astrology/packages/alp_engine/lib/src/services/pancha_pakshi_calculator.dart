import '../models/pancha_pakshi_activity.dart';
import '../models/pancha_pakshi_result.dart';
import '../models/pancha_pakshi_yama_row.dart';
import '../models/rise_set_times.dart';
import 'pancha_pakshi_mirror_tables.dart';

/// Builds Pancha Pakshi yama grids from sunrise/sunset and lunar paksha.
class PanchaPakshiCalculator {
  /// Creates [PanchaPakshiCalculator].
  const PanchaPakshiCalculator();

  /// Computes ten yama rows for [date] using traditional mirror tables.
  PanchaPakshiResult calculate({
    required DateTime date,
    required RiseSetTimes riseSet,
    required bool isShuklaPaksha,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final dayGroup = PanchaPakshiMirrorTables.dayGroupForWeekday(day.weekday);

    final dayDuration = _divideDuration(
      riseSet.sunset.difference(riseSet.sunrise),
      5,
    );
    final nightDuration = _divideDuration(
      riseSet.nextSunrise.difference(riseSet.sunset),
      5,
    );

    final rows = <PanchaPakshiYamaRow>[];

    var cursor = riseSet.sunrise;
    for (var yama = 0; yama < 5; yama++) {
      cursor = cursor.add(dayDuration);
      rows.add(
        PanchaPakshiYamaRow(
          serial: yama + 1,
          endTime: cursor,
          isDay: true,
          activities: PanchaPakshiMirrorTables.activitiesForYama(
            isShuklaPaksha: isShuklaPaksha,
            isDay: true,
            dayGroup: dayGroup,
            yamaIndex: yama,
          ),
        ),
      );
    }

    cursor = riseSet.sunset;
    for (var yama = 0; yama < 5; yama++) {
      cursor = cursor.add(nightDuration);
      rows.add(
        PanchaPakshiYamaRow(
          serial: yama + 6,
          endTime: cursor,
          isDay: false,
          activities: PanchaPakshiMirrorTables.activitiesForYama(
            isShuklaPaksha: isShuklaPaksha,
            isDay: false,
            dayGroup: dayGroup,
            yamaIndex: yama,
          ),
        ),
      );
    }

    return PanchaPakshiResult(
      isShuklaPaksha: isShuklaPaksha,
      dayGroup: dayGroup,
      rows: rows,
    );
  }

  static Duration _divideDuration(Duration duration, int parts) {
    return Duration(microseconds: duration.inMicroseconds ~/ parts);
  }
}

/// True when the Moon is waxing (Shukla paksha) at local sunrise.
bool isShuklaPakshaFromLongitudes({
  required double sunLongitude,
  required double moonLongitude,
}) {
  final elongation = (moonLongitude - sunLongitude + 360) % 360;
  return elongation < 180;
}
