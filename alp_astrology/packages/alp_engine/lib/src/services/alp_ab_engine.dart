import '../models/alp_ab_result.dart';
import '../models/alp_time_window.dart';
import '../utils/angle_utils.dart';
import 'alp_progression_service.dart';

/// Computes AB rasi slot windows and longitude on the 405-day / 12-rasi wheel.
///
/// Rules (see `docs/AB_TAB_UNDERSTANDING.md`):
/// - Parent window = active ALP nakshatra pada epoch (~405 days).
/// - Twelve equal slots of [AlpAbConstants.slotDays] each.
/// - Slot 0 starts at ALP rashi at pada epoch start; slots advance forward
///   through the zodiac.
/// - AB longitude linearly sweeps 0°→30° within the active rasi slot.
class AlpAbEngine {
  /// Creates [AlpAbEngine].
  const AlpAbEngine();

  /// Resolves AB slot and longitude for [eventLocalDateTime].
  AlpAbResult calculate({
    required AlpTimeWindow alpWindow,
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    final cycleStart = alpWindow.startTime;
    final measuredCycleDuration = alpWindow.endTime
        .difference(cycleStart)
        .inMicroseconds
        .toDouble() / 1e6;
    final cycleDurationSeconds = measuredCycleDuration > 0
        ? measuredCycleDuration
        : AlpAbConstants.cycleDurationSeconds;
    final cycleEnd = alpWindow.endTime.isAfter(cycleStart)
        ? alpWindow.endTime
        : _addSeconds(cycleStart, cycleDurationSeconds);
    final slotDurationSeconds = cycleDurationSeconds / AlpAbConstants.slotsPerCycle;

    final anchorRashiIndex = _rashiIndex(
      AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagnaLongitude,
        birthDateTime: birthDateTime,
        moment: cycleStart,
      ),
    );

    final elapsedSeconds = eventLocalDateTime
        .difference(cycleStart)
        .inMicroseconds
        .clamp(0, _secondsToMicros(cycleDurationSeconds))
        .toDouble() / 1e6;

    final slotIndex = (elapsedSeconds / slotDurationSeconds)
        .floor()
        .clamp(0, AlpAbConstants.slotsPerCycle - 1);

    final slotStart = _addSeconds(
      cycleStart,
      slotIndex * slotDurationSeconds,
    );
    final slotEnd = _addSeconds(
      cycleStart,
      (slotIndex + 1) * slotDurationSeconds,
    );

    final secondsIntoSlot = eventLocalDateTime
        .difference(slotStart)
        .inMicroseconds
        .clamp(0, _secondsToMicros(slotDurationSeconds))
        .toDouble() / 1e6;
    final progress = secondsIntoSlot / slotDurationSeconds;
    final activeRashiIndex = (anchorRashiIndex + slotIndex) % 12;
    final degreeInSign = progress * AlpAbConstants.degreesPerSlot;
    final abLongitude = AngleUtils.normalizeLongitude(
      activeRashiIndex * AlpAbConstants.degreesPerSlot + degreeInSign,
    );

    return AlpAbResult(
      cycleStartTime: cycleStart,
      cycleEndTime: cycleEnd,
      slotStartTime: slotStart,
      slotEndTime: slotEnd,
      slotIndex: slotIndex,
      anchorRashiIndex: anchorRashiIndex,
      activeRashiIndex: activeRashiIndex,
      abLongitude: abLongitude,
    );
  }

  static int _rashiIndex(double longitude) {
    return (AngleUtils.normalizeLongitude(longitude) / 30).floor() % 12;
  }

  static DateTime _addSeconds(DateTime start, double seconds) {
    final micros = (seconds * 1e6).round();
    return start.add(Duration(microseconds: micros));
  }

  static int _secondsToMicros(double seconds) => (seconds * 1e6).round();
}
