import 'package:alp_engine/alp_engine.dart'
    show EphemerisBirthInput, SiderealLongitudeCalibrator, SwissEphemerisService;
import 'package:flutter/foundation.dart';

import '../../../../settings/domain/ayanamsa_preference_mapper.dart';
import '../../../../settings/domain/calculation_preference_mapper.dart';
import '../../adapters/ephemeris_birth_input_mapper.dart';
import '../../models/birth_calculation_input.dart';
import '../../models/lagnam_calculation_result.dart';
import '../../services/ayanamsa_preference_service.dart';
import '../../utils/zodiac_sign.dart';
import '../contracts/lagnam_calculator.dart';

/// Production lagnam calculator backed by Swiss Ephemeris.
class LagnamCalculatorImpl implements LagnamCalculator {
  /// Creates [LagnamCalculatorImpl].
  LagnamCalculatorImpl({
    SwissEphemerisService? ephemerisService,
    AyanamsaPreferenceService? ayanamsaPreferenceService,
  })  : _ephemerisService = ephemerisService ?? SwissEphemerisService(),
        _ayanamsaPreferenceService =
            ayanamsaPreferenceService ?? AppAyanamsaPreferenceService();

  final SwissEphemerisService _ephemerisService;
  final AyanamsaPreferenceService _ayanamsaPreferenceService;

  @override
  Future<LagnamCalculationResult> calculate(BirthCalculationInput input) async {
    final request = input.request;
    final latitude = request.latitude;
    final longitude = request.longitude;
    if (latitude == null || longitude == null) {
      throw ArgumentError(
        'Latitude and longitude are required for lagnam calculation.',
      );
    }

    final ephemerisInput = EphemerisBirthInputMapper.fromEngineRequest(request);
    final siderealMode = _ayanamsaPreferenceService.selectedSiderealMode;
    final preferenceId = _ayanamsaPreferenceService.selectedPreferenceId;
    final bhavaStyleId = _ayanamsaPreferenceService.selectedBhavaStyleId;
    final houseSystem =
        CalculationPreferenceMapper.houseSystemFor(bhavaStyleId);

    await _ephemerisService.initialize(siderealMode: siderealMode);
    _ephemerisService.applySiderealMode(siderealMode);

    debugPrint(
      '[LagnamCalculatorImpl] ayanamsaPreference=$preferenceId '
      '(${AyanamsaPreferenceMapper.labelFor(preferenceId)}) '
      'bhavaStyle=$bhavaStyleId houseSystem=${houseSystem.name} '
      'siderealModeValue=${siderealMode.value} '
      'activeSiderealMode=${_ephemerisService.activeSiderealMode.value}',
    );

    final rawAscendant = await _ephemerisService.getSiderealAscendantLongitude(
      ephemerisInput,
      houseSystem: houseSystem,
    );
    final ascendantLongitude = SiderealLongitudeCalibrator.apply(
      rawAscendant,
      calibration: _ayanamsaPreferenceService.siderealCalibration,
    );
    final signName = ZodiacSign.nameForLongitude(ascendantLongitude);
    final degreeInSign = ZodiacSign.degreeInSign(ascendantLongitude);
    final utc = _toUtcDateTime(ephemerisInput);

    debugPrint(
      '[LagnamCalculatorImpl] '
      'local=${ephemerisInput.dateOfBirth.year}-'
      '${ephemerisInput.dateOfBirth.month.toString().padLeft(2, '0')}-'
      '${ephemerisInput.dateOfBirth.day.toString().padLeft(2, '0')} '
      '${ephemerisInput.timeOfBirthHour.toString().padLeft(2, '0')}:'
      '${ephemerisInput.timeOfBirthMinute.toString().padLeft(2, '0')}:'
      '${ephemerisInput.timeOfBirthSecond.toString().padLeft(2, '0')} '
      'tz=${ephemerisInput.timezone} '
      'offset=${ephemerisInput.resolvedTimezoneOffsetHours}h '
      'utc=$utc '
      'lat=$latitude lon=$longitude '
      'houseSystem=${houseSystem.name} '
      'lagna=$signName ${degreeInSign.toStringAsFixed(6)}° '
      'longitude=${ascendantLongitude.toStringAsFixed(8)}°',
    );

    return LagnamCalculationResult(
      signName: signName,
      degree: degreeInSign,
      longitude: ascendantLongitude,
    );
  }

  DateTime _toUtcDateTime(EphemerisBirthInput input) {
    final local = DateTime(
      input.dateOfBirth.year,
      input.dateOfBirth.month,
      input.dateOfBirth.day,
      input.timeOfBirthHour,
      input.timeOfBirthMinute,
      input.timeOfBirthSecond,
    );

    final offsetMinutes = (input.resolvedTimezoneOffsetHours * 60).round();
    return local.subtract(Duration(minutes: offsetMinutes));
  }
}
