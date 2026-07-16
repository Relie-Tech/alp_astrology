/// Dasha engine output model.
class DashaResult {
  /// Creates an immutable [DashaResult].
  const DashaResult({
    required this.periodName,
    required this.startDate,
    required this.endDate,
    this.summary,
  });

  /// Dasha period name.
  final String periodName;

  /// Start date of the period.
  final DateTime startDate;

  /// End date of the period.
  final DateTime endDate;

  /// Optional short interpretation text.
  final String? summary;
}

