import 'ayanamsa_type.dart';
import 'alp_calibration.dart';

/// Immutable runtime configuration for [AlpBoundaryEngine].
///
/// Holds ayanamsa and timezone policy only. Birth lagna is injected per call
/// via [AlpBoundaryEngine.calculateProgression] — never stored here.
class AlpCalculationConfig {
  /// Creates [AlpCalculationConfig].
  const AlpCalculationConfig({
    this.ayanamsaType = AyanamsaType.lahiri,
    this.siderealCalibration = const AlpSiderealCalibration(),
    this.progressionCalibration = AlpProgressionCalibration.legacy,
  });

  /// Sidereal ayanamsa policy (defaults to Lahiri / SE_SIDM_LAHIRI).
  final AyanamsaType ayanamsaType;

  /// Post-ephemeris sidereal longitude adjustment (arcseconds).
  final AlpSiderealCalibration siderealCalibration;

  /// Calendar-age → vikalai progression rate policy.
  final AlpProgressionCalibration progressionCalibration;
}
