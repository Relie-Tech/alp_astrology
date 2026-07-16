import 'package:alp_domain/alp_domain.dart';

import '../models/ephemeris_planet_position.dart';

/// Maps engine ephemeris models to domain [PlanetPosition] values.
class PlanetPositionMapper {
  const PlanetPositionMapper._();

  /// Maps a raw ephemeris position to a domain [PlanetPosition].
  ///
  /// House and sign are left unset because this mapper is for raw longitudes only.
  static PlanetPosition toDomain(EphemerisPlanetPosition position) {
    return PlanetPosition(
      planetName: position.planetName,
      longitude: position.longitude,
      latitude: position.latitude,
      house: 0,
      sign: '',
      isRetrograde: position.isRetrograde,
    );
  }

  /// Maps a list of raw ephemeris positions to domain [PlanetPosition] values.
  static List<PlanetPosition> toDomainList(
    List<EphemerisPlanetPosition> positions,
  ) {
    return positions.map(toDomain).toList(growable: false);
  }
}
