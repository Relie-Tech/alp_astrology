import 'alp_rashi_pada_window.dart';
import 'alp_duration_breakdown.dart';

/// Calendar window for the active ALP pada and its enclosing birth rashi epoch.
class AlpTimeWindow {
  /// Creates an immutable [AlpTimeWindow].
  const AlpTimeWindow({
    required this.birthDateTime,
    required this.eventDateTime,
    required this.padaIndex,
    required this.padaIndexInRashi,
    required this.rashiIndex,
    required this.startTime,
    required this.endTime,
    required this.padaStartLongitude,
    required this.padaEndLongitude,
    required this.rashiStartTime,
    required this.rashiEndTime,
    required this.rashiStartLongitude,
    required this.rashiEndLongitude,
    required this.traversedArcseconds,
    required this.elapsed,
    required this.remaining,
    required this.rashiTimeline,
  });

  /// Reference birth instant (progression anchor).
  final DateTime birthDateTime;

  /// Event instant when ALP lagna is evaluated (defaults to birth in callers).
  final DateTime eventDateTime;

  /// Zero-based pada index around the zodiac (0–107).
  final int padaIndex;

  /// Zero-based pada index inside the birth rashi (0–8).
  final int padaIndexInRashi;

  /// Zero-based sidereal rashi index (0 = Mesha … 11 = Meena).
  final int rashiIndex;

  /// Calendar instant when the active pada began.
  final DateTime startTime;

  /// Calendar instant when the active pada ends.
  final DateTime endTime;

  /// Sidereal longitude at active pada start (degrees, [0°, 360°)).
  final double padaStartLongitude;

  /// Sidereal longitude at active pada end (degrees, [0°, 360°)).
  final double padaEndLongitude;

  /// Absolute birth-rashi epoch start (1st pada boundary).
  final DateTime rashiStartTime;

  /// Absolute birth-rashi epoch end (calendar-mapped from remaining rashi arc).
  final DateTime rashiEndTime;

  /// Sidereal longitude at birth-rashi start (degrees).
  final double rashiStartLongitude;

  /// Sidereal longitude at birth-rashi end (degrees).
  final double rashiEndLongitude;

  /// Arcseconds traversed inside the active pada at [eventDateTime].
  final double traversedArcseconds;

  /// Elapsed block from pada [startTime] to [eventDateTime].
  final AlpDurationBreakdown elapsed;

  /// Remaining block from [eventDateTime] to pada [endTime].
  final AlpDurationBreakdown remaining;

  /// All pada windows spanning the birth-rashi epoch (chain-linked).
  final List<AlpRashiPadaWindow> rashiTimeline;

  /// Nominal pada span reference (actual span varies on the ephemeris grid).
  static const int padaDurationSeconds = 405 * 86400;

  /// Nominal rashi span reference (9 padas × ~405 days).
  static const int rashiDurationSeconds = 3645 * 86400;

  /// Nakshatra padas inside one rashi (9 × 3°20′ = 30°).
  static const int padasPerRashi = 9;

  /// Sum of independently computed elapsed and remaining second totals.
  int get totalSeconds => elapsed.totalSeconds + remaining.totalSeconds;

  /// Actual calendar span of the active pada window in seconds.
  int get padaSpanSeconds => endTime.difference(startTime).inSeconds;

  /// Actual calendar span of the birth-rashi epoch in seconds.
  int get rashiSpanSeconds =>
      rashiEndTime.difference(rashiStartTime).inSeconds;

  /// Seconds elapsed from [startTime] to [eventDateTime].
  int get elapsedSeconds => elapsed.totalSeconds;

  /// Seconds remaining from [eventDateTime] to [endTime].
  int get remainingSeconds => remaining.totalSeconds;

  /// Full padas completed inside the rashi before the active pada.
  int get completedPadasInRashiBeforeBirth => padaIndexInRashi;
}
