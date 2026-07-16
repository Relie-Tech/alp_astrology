import 'package:alp_engine/alp_engine.dart';

import '../../adapters/ephemeris_birth_input_mapper.dart';
import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../models/planet_position_calculation_result.dart';
import '../../services/ayanamsa_preference_service.dart';
import '../../utils/zodiac_sign.dart';
import '../contracts/planet_position_calculator.dart';

/// Production planet position calculator backed by Swiss Ephemeris.
class PlanetPositionCalculatorImpl implements PlanetPositionCalculator {
  /// Creates [PlanetPositionCalculatorImpl].
  PlanetPositionCalculatorImpl({
    SwissEphemerisService? ephemerisService,
    AyanamsaPreferenceService? ayanamsaPreferenceService,
  })  : _ephemerisService = ephemerisService ?? SwissEphemerisService(),
        _ayanamsaPreferenceService =
            ayanamsaPreferenceService ?? AppAyanamsaPreferenceService();

  final SwissEphemerisService _ephemerisService;
  final AyanamsaPreferenceService _ayanamsaPreferenceService;

  @override
  Future<PlanetPositionCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
  }) async {
    final ephemerisInput =
        EphemerisBirthInputMapper.fromEngineRequest(input.request);
    final siderealMode = _ayanamsaPreferenceService.selectedSiderealMode;
    await _ephemerisService.initialize(siderealMode: siderealMode);
    _ephemerisService.applySiderealMode(siderealMode);

    final rawPositions = await _ephemerisService.calculatePlanetaryLongitudes(
      ephemerisInput,
      siderealMode: siderealMode,
      useTrueNode: _ayanamsaPreferenceService.useTrueLunarNode,
    );

    final calibration = _ayanamsaPreferenceService.siderealCalibration;

    return PlanetPositionCalculationResult(
      positions: rawPositions
          .map(
            (position) {
              final longitude = SiderealLongitudeCalibrator.apply(
                position.longitude,
                calibration: calibration,
              );
              return PlanetPosition(
                planetName: position.planetName,
                signName: ZodiacSign.nameForLongitude(longitude),
                degree: ZodiacSign.degreeInSign(longitude),
                longitude: longitude,
                isRetrograde: position.isRetrograde,
              );
            },
          )
          .toList(growable: false),
    );
  }
}
