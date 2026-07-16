/// Single planet position output.
class PlanetPosition {
  /// Creates [PlanetPosition].
  const PlanetPosition({
    required this.planetName,
    required this.signName,
    this.degree,
    this.longitude,
    this.isRetrograde = false,
  });

  /// Planet name.
  final String planetName;

  /// Sign occupied by the planet.
  final String signName;

  /// Degree within sign.
  final double? degree;

  /// Sidereal ecliptic longitude in degrees.
  final double? longitude;

  /// Whether the planet is retrograde.
  final bool isRetrograde;
}

/// Output of planetary position calculation.
class PlanetPositionCalculationResult {
  /// Creates [PlanetPositionCalculationResult].
  const PlanetPositionCalculationResult({
    required this.positions,
  });

  /// Calculated planet positions.
  final List<PlanetPosition> positions;
}
