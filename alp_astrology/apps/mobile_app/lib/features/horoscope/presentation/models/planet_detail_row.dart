/// A single graha row for the planet details table.
class PlanetDetailRow {
  /// Creates [PlanetDetailRow].
  const PlanetDetailRow({
    required this.planetName,
    required this.longitude,
    required this.rasi,
    required this.nakshatra,
    required this.pada,
    required this.isRetrograde,
    required this.sortOrder,
  });

  /// Graha or lagna label.
  final String planetName;

  /// Sidereal ecliptic longitude in degrees (0–360).
  final double? longitude;

  /// Occupied rasi sign.
  final String rasi;

  /// Nakshatra name derived from longitude.
  final String nakshatra;

  /// Nakshatra pada (1–4).
  final int? pada;

  /// Whether the graha is retrograde.
  final bool isRetrograde;

  /// Traditional display order index.
  final int sortOrder;

  /// Formatted longitude for display.
  String get longitudeLabel {
    final value = longitude;
    if (value == null) {
      return '—';
    }
    return '${value.toStringAsFixed(2)}°';
  }

  /// Formatted pada for display.
  String get padaLabel {
    final value = pada;
    if (value == null) {
      return '—';
    }
    return value.toString();
  }

  /// Retrograde status label.
  String get retrogradeLabel => isRetrograde ? 'Retrograde' : 'Direct';
}
