import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../adapters/engine_adapter.dart';
import '../calculators/contracts/dasha_calculator.dart';
import '../calculators/implementations/dasha_calculator_impl.dart';
import '../models/birth_calculation_input.dart';

/// Recomputes Vimshottari dasha for a new reference moment without ephemeris work.
class HoroscopeDashaUpdater {
  /// Creates [HoroscopeDashaUpdater].
  const HoroscopeDashaUpdater({
    DashaCalculator? dashaCalculator,
    EngineAdapter? adapter,
  })  : _dashaCalculator = dashaCalculator ?? const DashaCalculatorImpl(),
        _adapter = adapter ?? const EngineAdapter();

  final DashaCalculator _dashaCalculator;
  final EngineAdapter _adapter;

  /// Applies [eventMoment] dasha to [base] while reusing birth-time chart data.
  Future<HoroscopeResult> applyEventMoment({
    required HoroscopeResult base,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
  }) async {
    final eventDetails = birthDetails.withDashaReferenceMoment(eventMoment);
    final request = _adapter.fromBirthDetails(eventDetails);
    final input = BirthCalculationInput(request: request);

    final dashaResult = await _dashaCalculator.calculate(
      input: input,
      lagnam: base.lagnamResult,
      planets: base.planetResult,
      nakshatra: base.nakshatraResult,
    );

    return HoroscopeResult(
      clientName: base.clientName,
      dateOfBirth: base.dateOfBirth,
      birthPlace: base.birthPlace,
      lagnam: base.lagnam,
      nakshatra: base.nakshatra,
      lagnamResult: base.lagnamResult,
      planetResult: base.planetResult,
      rasiChart: base.rasiChart,
      navamsaResult: base.navamsaResult,
      navamsaChart: base.navamsaChart,
      nakshatraResult: base.nakshatraResult,
      dashaResult: dashaResult,
    );
  }
}
