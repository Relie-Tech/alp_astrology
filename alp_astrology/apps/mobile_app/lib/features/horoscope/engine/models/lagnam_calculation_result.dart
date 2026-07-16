/// Output of lagnam (ascendant) calculation.
class LagnamCalculationResult {
  /// Creates [LagnamCalculationResult].
  const LagnamCalculationResult({
    required this.signName,
    this.degree,
    this.longitude,
  });

  /// Ascendant sign name.
  final String signName;

  /// Ascendant degree within sign.
  final double? degree;

  /// Absolute sidereal longitude (0-360) of ascendant.
  final double? longitude;

  /// Ascendant rasi.
  String get ascendantRasi => signName;

  /// Lagnam name.
  String get lagnamName => signName;
}
