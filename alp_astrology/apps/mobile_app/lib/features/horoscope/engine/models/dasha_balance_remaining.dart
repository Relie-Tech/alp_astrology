/// Remaining time in the current Vimshottari mahadasha.
class DashaBalanceRemaining {
  /// Creates [DashaBalanceRemaining].
  const DashaBalanceRemaining({
    required this.lord,
    required this.years,
    required this.yearsPart,
    required this.monthsPart,
    required this.daysPart,
  });

  /// Current mahadasha lord.
  final String lord;

  /// Remaining duration as fractional years.
  final double years;

  /// Whole years remaining.
  final int yearsPart;

  /// Months remaining.
  final int monthsPart;

  /// Days remaining.
  final int daysPart;

  /// Human-readable remaining balance label.
  String get label =>
      '$yearsPart years, $monthsPart months, $daysPart days';
}
