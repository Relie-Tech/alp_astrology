/// Output of nakshatra calculation.
class NakshatraCalculationResult {
  /// Creates [NakshatraCalculationResult].
  const NakshatraCalculationResult({
    required this.name,
    this.pada,
  });

  /// Nakshatra name.
  final String name;

  /// Nakshatra pada (1-4).
  final int? pada;
}
