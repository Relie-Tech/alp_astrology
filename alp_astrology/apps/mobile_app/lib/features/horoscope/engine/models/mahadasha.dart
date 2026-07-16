/// A single Vimshottari mahadasha period.
class Mahadasha {
  /// Creates [Mahadasha].
  const Mahadasha({
    required this.lord,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
  });

  /// Mahadasha lord (Ketu, Venus, Sun, etc.).
  final String lord;

  /// Period start timestamp.
  final DateTime startAt;

  /// Period end timestamp.
  final DateTime endAt;

  /// Duration of this period in years (balance for birth mahadasha).
  final double durationYears;

  /// Whether [date] falls within this mahadasha.
  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }
}
