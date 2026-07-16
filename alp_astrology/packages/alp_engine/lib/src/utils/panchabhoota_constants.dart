/// Panchabhoota element cycle and sub-division weights.
abstract final class PanchabhootaConstants {
  /// Five elements per Mukkuna Velai slot (Aarohanam order).
  static const List<String> elementKeys = <String>[
    'ether_male',
    'earth_male',
    'water_female',
    'fire',
    'air',
  ];

  /// Weight parts within one Mukkuna slot (sum = 30).
  /// Maps to 30, 6, 12, 18, 24 minutes in a 90-minute slot.
  static const List<int> weightParts = <int>[10, 2, 4, 6, 8];

  /// Starting element index (0 = Ether[M]) for each weekday.
  static const Map<int, int> startElementByWeekday = <int, int>{
    DateTime.sunday: 0,
    DateTime.monday: 0,
    DateTime.tuesday: 0,
    DateTime.wednesday: 0,
    DateTime.thursday: 0,
    DateTime.friday: 0,
    DateTime.saturday: 0,
  };
}
