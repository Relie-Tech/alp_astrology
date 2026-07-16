import '../models/pancha_pakshi_activity.dart';

/// Mirror-table seeds for Pancha Pakshi main yama activities.
///
/// Based on Agastya / Pulippani weekday groupings with Thursday Krishna
/// day row calibrated to the ALP reference grid.
abstract final class PanchaPakshiMirrorTables {
  /// Activity indices for yama 1: Rule, Eat, Walk, Sleep, Die.
  static const List<PanchaPakshiActivity> activityOrder =
      PanchaPakshiActivity.values;

  /// Shukla paksha day yama-1 activities by weekday group.
  static const List<List<int>> shuklaDay = <List<int>>[
    <int>[1, 0, 2, 4, 3], // Sun, Tue — VedAstro reference
    <int>[2, 3, 4, 0, 1], // Mon, Wed, Sat
    <int>[0, 2, 1, 4, 3], // Thu
    <int>[4, 1, 0, 3, 2], // Fri
  ];

  /// Krishna paksha day yama-1 activities by weekday group.
  static const List<List<int>> krishnaDay = <List<int>>[
    <int>[3, 1, 4, 2, 0],
    <int>[1, 4, 2, 0, 3],
    <int>[3, 4, 1, 2, 0], // Thu — ALP 18-06-2026 reference
    <int>[0, 3, 2, 1, 4],
  ];

  /// Shukla paksha night yama-1 activities by weekday group.
  static const List<List<int>> shuklaNight = <List<int>>[
    <int>[0, 2, 3, 1, 4],
    <int>[1, 3, 4, 2, 0],
    <int>[2, 4, 0, 3, 1],
    <int>[3, 0, 1, 4, 2],
  ];

  /// Krishna paksha night yama-1 activities by weekday group.
  static const List<List<int>> krishnaNight = <List<int>>[
    <int>[2, 4, 1, 3, 0],
    <int>[3, 0, 2, 4, 1],
    <int>[4, 1, 3, 0, 2],
    <int>[0, 2, 4, 1, 3],
  ];

  /// Maps [weekday] (`DateTime.monday`…`DateTime.sunday`) to group 0–3.
  static int dayGroupForWeekday(int weekday) {
    switch (weekday) {
      case DateTime.sunday:
      case DateTime.tuesday:
        return 0;
      case DateTime.monday:
      case DateTime.wednesday:
      case DateTime.saturday:
        return 1;
      case DateTime.thursday:
        return 2;
      case DateTime.friday:
        return 3;
      default:
        return 0;
    }
  }

  /// Yama-1 activity indices for birds ordered vulture → peacock.
  static List<int> yamaOneIndices({
    required bool isShuklaPaksha,
    required bool isDay,
    required int dayGroup,
  }) {
    final table = isShuklaPaksha
        ? (isDay ? shuklaDay : shuklaNight)
        : (isDay ? krishnaDay : krishnaNight);
    return table[dayGroup];
  }

  /// Activities for [yamaIndex] (0–4) inside a day/night segment.
  static List<PanchaPakshiActivity> activitiesForYama({
    required bool isShuklaPaksha,
    required bool isDay,
    required int dayGroup,
    required int yamaIndex,
  }) {
    final seed = yamaOneIndices(
      isShuklaPaksha: isShuklaPaksha,
      isDay: isDay,
      dayGroup: dayGroup,
    );

    return [
      for (final birdIndex in List<int>.generate(5, (index) => index))
        activityOrder[(seed[birdIndex] + yamaIndex) % activityOrder.length],
    ];
  }
}
