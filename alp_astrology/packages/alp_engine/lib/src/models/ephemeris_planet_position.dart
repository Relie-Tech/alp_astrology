/// Raw sidereal planetary position from Swiss Ephemeris.
class EphemerisPlanetPosition {
  /// Creates a raw ephemeris planet position.
  const EphemerisPlanetPosition({
    required this.planetName,
    required this.longitude,
    required this.latitude,
    this.isRetrograde = false,
  });

  /// Planet label (for example, Sun, Moon, Rahu).
  final String planetName;

  /// Sidereal ecliptic longitude in degrees (0–360).
  final double longitude;

  /// Ecliptic latitude in degrees.
  final double latitude;

  /// Whether the planet is retrograde.
  final bool isRetrograde;
}
