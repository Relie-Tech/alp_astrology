/// Mukkuna Velai weekday tables (ALP / Agastya style).
abstract final class MukkunaVelaiConstants {
  static const int slotCount = 16;

  static const List<String> gunaKeys = <String>[
    'sathvikam',
    'rakshasam',
    'thamasam',
  ];

  /// Starting guna index (0 = Sathvikam, 1 = Rakshasam, 2 = Thamasam) for each weekday.
  static const Map<int, int> startGunaByWeekday = <int, int>{
    DateTime.sunday: 2,
    DateTime.monday: 0,
    DateTime.tuesday: 1,
    DateTime.wednesday: 2,
    DateTime.thursday: 0,
    DateTime.friday: 1,
    DateTime.saturday: 2,
  };
}
