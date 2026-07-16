import '../models/alp_calculation_config.dart';
import '../models/alp_time_window.dart';
import 'alp_boundary_engine.dart';

/// Runs linear ALP boundaries using user-supplied birth lagna (no ephemeris override).
class AlpEphemerisBoundaryEngine {
  /// Creates [AlpEphemerisBoundaryEngine].
  AlpEphemerisBoundaryEngine({
    required AlpBoundaryEngine boundaryEngine,
  }) : _boundaryEngine = boundaryEngine;

  /// Convenience factory with optional [AlpCalculationConfig] policy.
  factory AlpEphemerisBoundaryEngine.fromConfig({
    AlpCalculationConfig config = const AlpCalculationConfig(),
    AlpBoundaryEngine? boundaryEngine,
  }) {
    return AlpEphemerisBoundaryEngine(
      boundaryEngine: boundaryEngine ?? AlpBoundaryEngine(config: config),
    );
  }

  final AlpBoundaryEngine _boundaryEngine;

  /// Computes pada boundaries using the injected [birthLagnaLongitude].
  Future<AlpTimeWindow> calculateBoundaries({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    DateTime? eventDateTime,
  }) async {
    final epoch = _boundaryEngine.buildJulianEpoch(
      birthLagnaLongitude: birthLagnaLongitude,
      birthLocalDateTime: birthDateTime,
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: timezoneOffsetHours,
    );

    return _boundaryEngine.calculateBoundaries(
      birthLagnaLongitude: birthLagnaLongitude,
      epoch: epoch,
      eventLocalDateTime: eventDateTime ?? birthDateTime,
      birthDateTime: birthDateTime,
    );
  }
}
