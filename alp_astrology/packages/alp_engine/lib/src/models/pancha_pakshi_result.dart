import 'pancha_pakshi_yama_row.dart';

/// Pancha Pakshi timetable for a calendar day.
class PanchaPakshiResult {
  /// Creates [PanchaPakshiResult].
  const PanchaPakshiResult({
    required this.isShuklaPaksha,
    required this.dayGroup,
    required this.rows,
  });

  /// True when the Moon is in the bright fortnight (waxing).
  final bool isShuklaPaksha;

  /// Weekday group index (0–3).
  final int dayGroup;

  /// Ten yama rows (five day + five night).
  final List<PanchaPakshiYamaRow> rows;
}
