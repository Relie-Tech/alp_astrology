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

  /// Starting element index for each weekday (Sun/Tue: Fire=3, Mon/Fri: Water=2, Wed: Earth=1, Thu: Ether=0, Sat: Air=4).
  static const Map<int, int> startElementByWeekday = <int, int>{
    DateTime.sunday: 3,
    DateTime.monday: 2,
    DateTime.tuesday: 3,
    DateTime.wednesday: 1,
    DateTime.thursday: 0,
    DateTime.friday: 2,
    DateTime.saturday: 4,
  };
}
