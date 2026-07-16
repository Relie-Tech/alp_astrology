import '../../models/birth_calculation_input.dart';

import '../../models/dasha_calculation_result.dart';

import '../../models/lagnam_calculation_result.dart';

import '../../models/nakshatra_calculation_result.dart';

import '../../models/planet_position_calculation_result.dart';

import '../../services/vimshottari_antardasha_engine.dart';

import '../../services/vimshottari_dasha_engine.dart';

import '../../validators/antardasha_validator.dart';

import '../contracts/dasha_calculator.dart';



/// Production Vimshottari dasha calculator.

class DashaCalculatorImpl implements DashaCalculator {

  /// Creates [DashaCalculatorImpl].

  const DashaCalculatorImpl({

    VimshottariDashaEngine? engine,

    VimshottariAntardashaEngine? antardashaEngine,

  })  : _engine = engine ?? const VimshottariDashaEngine(),

        _antardashaEngine =

            antardashaEngine ?? const VimshottariAntardashaEngine();



  final VimshottariDashaEngine _engine;

  final VimshottariAntardashaEngine _antardashaEngine;



  @override

  Future<DashaCalculationResult> calculate({

    required BirthCalculationInput input,

    required LagnamCalculationResult lagnam,

    required PlanetPositionCalculationResult planets,

    required NakshatraCalculationResult nakshatra,

  }) async {

    final moon = planets.positions.firstWhere(

      (planet) => planet.planetName == 'Moon',

      orElse: () => throw ArgumentError('Moon position is required for dasha.'),

    );

    final moonLongitude = moon.longitude;

    if (moonLongitude == null) {

      throw ArgumentError('Moon longitude is required for dasha.');

    }



    final referenceDate =
        input.request.dashaReferenceDate ?? DateTime.now();

    final result = _engine.calculate(

      moonLongitude: moonLongitude,

      nakshatraName: nakshatra.name,

      birthDate: input.request.dateTimeOfBirth,

      referenceDate: referenceDate,

    );



    final antardashaTimeline = _antardashaEngine.generate(

      timeline: result.timeline,

      referenceDate: referenceDate,

    );

    final validation = AntardashaValidator.validate(antardashaTimeline);

    if (!validation.isValid) {

      throw StateError(

        'Generated antardasha timeline failed validation: '

        '${validation.issues.join('; ')}',

      );

    }



    final currentAntardasha = _antardashaEngine.currentAntardasha(
      timeline: antardashaTimeline,
      referenceDate: referenceDate,
    );
    final currentPratyantardasha = _antardashaEngine.currentPratyantardasha(
      timeline: antardashaTimeline,
      referenceDate: referenceDate,
    );
    final currentSookshmadasha = _antardashaEngine.currentSookshmadasha(
      timeline: antardashaTimeline,
      referenceDate: referenceDate,
    );
    final currentPranadasha = _antardashaEngine.currentPranadasha(
      timeline: antardashaTimeline,
      referenceDate: referenceDate,
    );

    return DashaCalculationResult(
      currentMahadasha: result.currentMahadasha,
      currentAntardasha: currentAntardasha,
      currentPratyantardasha: currentPratyantardasha,
      currentSookshmadasha: currentSookshmadasha,
      currentPranadasha: currentPranadasha,
      balanceAtBirth: result.balanceAtBirth,
      balanceRemaining: result.balanceRemaining,
      timeline: result.timeline,
      antardashaTimeline: antardashaTimeline,
    );

  }

}


