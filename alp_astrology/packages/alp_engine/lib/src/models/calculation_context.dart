import 'package:alp_domain/alp_domain.dart';

/// Mutable-by-replacement context container shared across pipeline stages.
class CalculationContext {
  /// Creates a [CalculationContext].
  const CalculationContext({
    required this.clientProfile,
    this.planetPositions = const <PlanetPosition>[],
    this.lagnamResult,
    this.nakshatraResult,
    this.navamsaResult,
    this.dashaResults = const <DashaResult>[],
  });

  /// Client profile used as base input.
  final ClientProfile clientProfile;

  /// Planet calculation output.
  final List<PlanetPosition> planetPositions;

  /// Lagnam stage output placeholder.
  final HoroscopeResult? lagnamResult;

  /// Nakshatra stage output placeholder.
  final HoroscopeResult? nakshatraResult;

  /// Navamsa stage output placeholder.
  final HoroscopeResult? navamsaResult;

  /// Dasha output.
  final List<DashaResult> dashaResults;
}
