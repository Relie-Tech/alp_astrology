import 'pancha_pakshi_activity.dart';

/// One Pancha Pakshi yama row (end time + five bird activities).
class PanchaPakshiYamaRow {
  /// Creates [PanchaPakshiYamaRow].
  const PanchaPakshiYamaRow({
    required this.serial,
    required this.endTime,
    required this.isDay,
    required this.activities,
  });

  /// Serial number (1–10).
  final int serial;

  /// Local end time of this yama.
  final DateTime endTime;

  /// Whether this yama belongs to the day segment.
  final bool isDay;

  /// Activities for [PanchaPakshiBird] index order.
  final List<PanchaPakshiActivity> activities;
}
