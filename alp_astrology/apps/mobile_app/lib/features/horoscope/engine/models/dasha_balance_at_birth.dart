/// Remaining Vimshottari mahadasha time at birth.
class DashaBalanceAtBirth {
  /// Creates [DashaBalanceAtBirth].
  const DashaBalanceAtBirth({
    required this.lord,
    required this.years,
    required this.yearsPart,
    required this.monthsPart,
    required this.daysPart,
  });

  /// Birth mahadasha lord.
  final String lord;

  /// Balance as fractional years.
  final double years;

  /// Whole years component of the balance.
  final int yearsPart;

  /// Months component of the balance.
  final int monthsPart;

  /// Days component of the balance.
  final int daysPart;

  /// Human-readable balance label.
  String get label =>
      '$lord: $yearsPart years, $monthsPart months, $daysPart days';
}
