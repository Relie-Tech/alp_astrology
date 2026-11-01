import 'package:alp_engine/alp_engine.dart'
    show AlpMandiEngine, EphemerisBirthInput, SwissEphemerisService;

import '../calculators/contracts/dasha_calculator.dart';
import '../calculators/contracts/lagnam_calculator.dart';
import '../calculators/contracts/nakshatra_calculator.dart';
import '../calculators/contracts/navamsa_calculator.dart';
import '../calculators/contracts/planet_position_calculator.dart';
import '../calculators/implementations/dasha_calculator_impl.dart';
import '../calculators/implementations/lagnam_calculator_impl.dart';
import '../calculators/implementations/nakshatra_calculator_impl.dart';
import '../calculators/implementations/navamsa_calculator_impl.dart';
import '../calculators/implementations/planet_position_calculator_impl.dart';
import '../models/birth_calculation_input.dart';
import '../models/horoscope_calculation_output.dart';
import '../models/engine_calculation_request.dart';
import '../services/ayanamsa_preference_service.dart';
import '../services/navamsa_chart_generator.dart';
import '../services/rasi_chart_generator.dart';

/// Executes the ordered horoscope calculation sequence.
///
/// BirthDetails
///   → [LagnamCalculator]
///   → [PlanetPositionCalculator]
///   → [RasiChartGenerator]
///   → [NavamsaCalculator]
///   → [NavamsaChartGenerator]
///   → [NakshatraCalculator]
///   → [DashaCalculator]
///   → [HoroscopeCalculationOutput]
class HoroscopeCalculationPipeline {
  /// Creates [HoroscopeCalculationPipeline].
  HoroscopeCalculationPipeline({
    required LagnamCalculator lagnamCalculator,
    required PlanetPositionCalculator planetPositionCalculator,
    required NavamsaCalculator navamsaCalculator,
    required NakshatraCalculator nakshatraCalculator,
    required DashaCalculator dashaCalculator,
    RasiChartGenerator? rasiChartGenerator,
    NavamsaChartGenerator? navamsaChartGenerator,
  })  : _lagnamCalculator = lagnamCalculator,
        _planetPositionCalculator = planetPositionCalculator,
        _navamsaCalculator = navamsaCalculator,
        _nakshatraCalculator = nakshatraCalculator,
        _dashaCalculator = dashaCalculator,
        _rasiChartGenerator = rasiChartGenerator ?? const RasiChartGenerator(),
        _navamsaChartGenerator =
            navamsaChartGenerator ?? const NavamsaChartGenerator();

  final LagnamCalculator _lagnamCalculator;
  final PlanetPositionCalculator _planetPositionCalculator;
  final NavamsaCalculator _navamsaCalculator;
  final NakshatraCalculator _nakshatraCalculator;
  final DashaCalculator _dashaCalculator;
  final RasiChartGenerator _rasiChartGenerator;
  final NavamsaChartGenerator _navamsaChartGenerator;

  /// Default production pipeline with Swiss Ephemeris calculations.
  factory HoroscopeCalculationPipeline.production({
    AyanamsaPreferenceService? ayanamsaPreferenceService,
  }) {
    final ayanamsaService =
        ayanamsaPreferenceService ?? AppAyanamsaPreferenceService();
    return HoroscopeCalculationPipeline(
      lagnamCalculator: LagnamCalculatorImpl(
        ayanamsaPreferenceService: ayanamsaService,
      ),
      planetPositionCalculator: PlanetPositionCalculatorImpl(
        ayanamsaPreferenceService: ayanamsaService,
      ),
      navamsaCalculator: const NavamsaCalculatorImpl(),
      nakshatraCalculator: const NakshatraCalculatorImpl(),
      dashaCalculator: const DashaCalculatorImpl(),
    );
  }

  /// Runs calculators in the defined sequence.
  Future<HoroscopeCalculationOutput> execute(
    EngineCalculationRequest request,
  ) async {
    final input = BirthCalculationInput(request: request);

    final lagnam = await _lagnamCalculator.calculate(input);
    final planets = await _planetPositionCalculator.calculate(
      input: input,
      lagnam: lagnam,
    );
    final rasiChart = _rasiChartGenerator.generate(
      lagnam: lagnam,
      planets: planets,
    );
    final navamsa = await _navamsaCalculator.calculate(
      lagnam: lagnam,
      planets: planets,
    );
    final navamsaChart = _navamsaChartGenerator.generate(
      navamsa: navamsa,
      planets: planets,
    );
    final nakshatra = await _nakshatraCalculator.calculate(
      input: input,
      lagnam: lagnam,
      planets: planets,
    );
    final dasha = await _dashaCalculator.calculate(
      input: input,
      lagnam: lagnam,
      planets: planets,
      nakshatra: nakshatra,
    );

    double? mandiLongitude;
    final lat = request.latitude;
    final lon = request.longitude;
    if (lat != null && lon != null) {
      try {
        final ephemeris = SwissEphemerisService();
        final tz = request.timezone.isNotEmpty ? request.timezone : 'Asia/Kolkata';
        final tzOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(tz);
        final mandiResult = await const AlpMandiEngine().calculate(
          birthDateTime: request.dateOfBirth,
          latitude: lat,
          longitude: lon,
          timezoneOffsetHours: tzOffset,
          ephemerisService: ephemeris,
        );
        mandiLongitude = mandiResult.mandiLongitude;
      } catch (_) {
        // Fallback gracefully when native ephemeris library is unavailable.
      }
    }

    return HoroscopeCalculationOutput(
      request: request,
      lagnam: lagnam,
      planets: planets,
      rasiChart: rasiChart,
      navamsa: navamsa,
      navamsaChart: navamsaChart,
      nakshatra: nakshatra,
      dasha: dasha,
      mandiLongitude: mandiLongitude,
    );
  }
}
