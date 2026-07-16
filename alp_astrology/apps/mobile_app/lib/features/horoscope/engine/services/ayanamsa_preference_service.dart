import 'package:alp_engine/alp_engine.dart';
import 'package:sweph/sweph.dart';

import '../../../settings/domain/ayanamsa_preference_mapper.dart';
import '../../../settings/domain/calculation_preference_mapper.dart';
import '../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';

/// Reads the user's selected ayanamsa from app calculation preferences.
abstract class AyanamsaPreferenceService {
  /// Currently selected preference id (for example `lahiri`).
  String get selectedPreferenceId;

  /// Swiss Ephemeris sidereal mode for the current preference.
  SiderealMode get selectedSiderealMode;

  /// Post-ephemeris sidereal calibration (legacy ALP parity + custom offset).
  AlpSiderealCalibration get siderealCalibration;

  /// ALP calendar-age progression rate calibration.
  AlpProgressionCalibration get progressionCalibration;

  /// Bhava style preference id (for example `sripathi`).
  String get selectedBhavaStyleId;

  /// Lunar node preference id (`true` or `mean`).
  String get selectedLunarNodeId;

  /// Whether Swiss Ephemeris should use the true lunar node for Rahu/Ketu.
  bool get useTrueLunarNode;
}

/// Default [AyanamsaPreferenceService] backed by app notifiers.
class AppAyanamsaPreferenceService implements AyanamsaPreferenceService {
  @override
  String get selectedPreferenceId => ayanamsaPreferenceNotifier.value;

  @override
  SiderealMode get selectedSiderealMode =>
      AyanamsaPreferenceMapper.toSiderealMode(selectedPreferenceId);

  @override
  AlpSiderealCalibration get siderealCalibration {
    var offsetArcseconds = switch (selectedPreferenceId) {
      'lahiri' => 0.0,
      'custom' => 0.0,
      _ => 0.0,
    };

    if (selectedPreferenceId == 'custom') {
      final customDegrees = customAyanamsaDegreesNotifier.value;
      final customArcseconds = customDegrees.abs() * 3600;
      offsetArcseconds += customAyanamsaSubtractNotifier.value
          ? customArcseconds
          : -customArcseconds;
    }

    return AlpSiderealCalibration(offsetArcseconds: offsetArcseconds);
  }

  @override
  AlpProgressionCalibration get progressionCalibration =>
      AlpProgressionCalibration.legacy;

  @override
  String get selectedBhavaStyleId => bhavaStyleNotifier.value;

  @override
  String get selectedLunarNodeId => lunarNodeNotifier.value;

  @override
  bool get useTrueLunarNode =>
      CalculationPreferenceMapper.useTrueNode(selectedLunarNodeId);
}
