import 'package:alp_domain/alp_domain.dart';

/// Final output envelope produced by the calculation pipeline.
class CalculationOutput {
  /// Creates an immutable [CalculationOutput].
  const CalculationOutput({
    required this.clientId,
    this.planetPositions = const <PlanetPosition>[],
    this.lagnamResult,
    this.nakshatraResult,
    this.navamsaResult,
    this.dashaResults = const <DashaResult>[],
    this.generatedAt,
  });

  /// Source client id.
  final String clientId;

  /// Planet output.
  final List<PlanetPosition> planetPositions;

  /// Lagnam output.
  final HoroscopeResult? lagnamResult;

  /// Nakshatra output.
  final HoroscopeResult? nakshatraResult;

  /// Navamsa output.
  final HoroscopeResult? navamsaResult;

  /// Dasha output.
  final List<DashaResult> dashaResults;

  /// Optional generation timestamp.
  final DateTime? generatedAt;
}
