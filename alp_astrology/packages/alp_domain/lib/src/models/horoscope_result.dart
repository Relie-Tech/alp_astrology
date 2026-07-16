import 'planet_position.dart';

/// Generic horoscope output payload.
class HoroscopeResult {
  /// Creates an immutable [HoroscopeResult].
  const HoroscopeResult({
    required this.title,
    required this.generatedAt,
    this.overview,
    this.planetPositions = const <PlanetPosition>[],
  });

  /// Display title of the horoscope output.
  final String title;

  /// Timestamp when the result was generated.
  final DateTime generatedAt;

  /// Optional high-level summary.
  final String? overview;

  /// Planetary positions used by downstream consumers.
  final List<PlanetPosition> planetPositions;
}

