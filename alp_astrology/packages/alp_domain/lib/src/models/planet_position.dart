/// Planetary positional snapshot in a horoscope chart.
class PlanetPosition {
  /// Creates an immutable [PlanetPosition].
  const PlanetPosition({
    required this.planetName,
    required this.longitude,
    required this.latitude,
    required this.house,
    required this.sign,
    this.isRetrograde = false,
  });

  /// Planet label (for example, Sun, Moon, Mars).
  final String planetName;

  /// Ecliptic longitude in degrees.
  final double longitude;

  /// Ecliptic latitude in degrees.
  final double latitude;

  /// House number where the planet is placed.
  final int house;

  /// Zodiac sign name.
  final String sign;

  /// Indicates whether the planet is retrograde.
  final bool isRetrograde;
}

