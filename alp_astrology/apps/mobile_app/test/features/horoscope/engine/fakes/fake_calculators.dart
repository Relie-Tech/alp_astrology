import 'package:alp_mobile_app/features/horoscope/engine/services/vimshottari_antardasha_engine.dart';
import 'package:alp_mobile_app/features/horoscope/engine/calculators/contracts/dasha_calculator.dart';
import 'package:alp_mobile_app/features/horoscope/engine/calculators/contracts/lagnam_calculator.dart';
import 'package:alp_mobile_app/features/horoscope/engine/calculators/contracts/nakshatra_calculator.dart';
import 'package:alp_mobile_app/features/horoscope/engine/calculators/contracts/navamsa_calculator.dart';
import 'package:alp_mobile_app/features/horoscope/engine/calculators/contracts/planet_position_calculator.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/birth_calculation_input.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_balance_at_birth.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_balance_remaining.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_timeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/mahadasha.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/lagnam_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/nakshatra_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/navamsa_position.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/planet_position_calculation_result.dart';

/// Test double for [LagnamCalculator].
class FakeLagnamCalculator implements LagnamCalculator {
  int callCount = 0;

  @override
  Future<LagnamCalculationResult> calculate(BirthCalculationInput input) async {
    callCount++;
    return const LagnamCalculationResult(signName: 'Mesha', degree: 10, longitude: 10);
  }
}

/// Test double for [PlanetPositionCalculator].
class FakePlanetPositionCalculator implements PlanetPositionCalculator {
  int callCount = 0;
  LagnamCalculationResult? receivedLagnam;

  @override
  Future<PlanetPositionCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
  }) async {
    callCount++;
    receivedLagnam = lagnam;
    return const PlanetPositionCalculationResult(positions: []);
  }
}

/// Test double for [NavamsaCalculator].
class FakeNavamsaCalculator implements NavamsaCalculator {
  int callCount = 0;

  @override
  Future<NavamsaCalculationResult> calculate({
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  }) async {
    callCount++;
    return const NavamsaCalculationResult(
      positions: [
        NavamsaPosition(
          bodyName: 'Sun',
          signName: 'Mesha',
          signNumber: 1,
        ),
        NavamsaPosition(
          bodyName: 'Lagna',
          signName: 'Mesha',
          signNumber: 1,
        ),
      ],
    );
  }
}

/// Test double for [NakshatraCalculator].
class FakeNakshatraCalculator implements NakshatraCalculator {
  int callCount = 0;

  @override
  Future<NakshatraCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
  }) async {
    callCount++;
    return const NakshatraCalculationResult(name: 'FakeNakshatra');
  }
}

/// Test double for [DashaCalculator].
class FakeDashaCalculator implements DashaCalculator {
  int callCount = 0;

  @override
  Future<DashaCalculationResult> calculate({
    required BirthCalculationInput input,
    required LagnamCalculationResult lagnam,
    required PlanetPositionCalculationResult planets,
    required NakshatraCalculationResult nakshatra,
  }) async {
    callCount++;
    final birth = Mahadasha(
      lord: 'Ketu',
      startAt: DateTime(1990, 1, 1),
      endAt: DateTime(1997, 1, 1),
      durationYears: 7,
    );
    const antardashaEngine = VimshottariAntardashaEngine();
    final timeline = DashaTimeline(mahadashas: <Mahadasha>[birth]);
    final antardashaTimeline = antardashaEngine.generate(
      timeline: timeline,
      referenceDate: DateTime(1993, 1, 1),
    );
    final currentAntardasha = antardashaEngine.currentAntardasha(
      timeline: antardashaTimeline,
      referenceDate: DateTime(1993, 1, 1),
    );
    final currentPratyantardasha = antardashaEngine.currentPratyantardasha(
      timeline: antardashaTimeline,
      referenceDate: DateTime(1993, 1, 1),
    );
    final currentSookshmadasha = antardashaEngine.currentSookshmadasha(
      timeline: antardashaTimeline,
      referenceDate: DateTime(1993, 1, 1),
    );
    final currentPranadasha = antardashaEngine.currentPranadasha(
      timeline: antardashaTimeline,
      referenceDate: DateTime(1993, 1, 1),
    );
    return DashaCalculationResult(
      currentMahadasha: birth,
      currentAntardasha: currentAntardasha,
      currentPratyantardasha: currentPratyantardasha,
      currentSookshmadasha: currentSookshmadasha,
      currentPranadasha: currentPranadasha,
      balanceAtBirth: const DashaBalanceAtBirth(
        lord: 'Ketu',
        years: 7,
        yearsPart: 7,
        monthsPart: 0,
        daysPart: 0,
      ),
      balanceRemaining: const DashaBalanceRemaining(
        lord: 'Ketu',
        years: 7,
        yearsPart: 7,
        monthsPart: 0,
        daysPart: 0,
      ),
      timeline: timeline,
      antardashaTimeline: antardashaTimeline,
    );
  }
}
