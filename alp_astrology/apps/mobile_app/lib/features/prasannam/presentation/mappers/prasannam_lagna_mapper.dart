import '../../../horoscope/domain/entities/horoscope_result.dart';
import '../../../horoscope/engine/calculators/implementations/navamsa_calculator_impl.dart';
import '../../../horoscope/engine/models/lagnam_calculation_result.dart';
import '../../../horoscope/engine/services/navamsa_chart_generator.dart';
import '../../../horoscope/engine/services/rasi_chart_generator.dart';
import '../../../horoscope/engine/utils/zodiac_sign.dart';

/// Builds the Prasannam-shifted lagna chart from a current-moment result.
abstract final class PrasannamLagnaMapper {
  static const _rasiChartGenerator = RasiChartGenerator();
  static const _navamsaCalculator = NavamsaCalculatorImpl();
  static const _navamsaChartGenerator = NavamsaChartGenerator();

  /// Prasannam lagna = (current lagna longitude + prashnaNumber × 3) mod 360.
  static double prasannamLongitude({
    required double currentLagnaLongitude,
    required int prashnaNumber,
  }) {
    return _normalize(currentLagnaLongitude + prashnaNumber * 3.0);
  }

  /// Same planets as [current]; lagna / rasi / navamsa rebuilt for Prasannam.
  static Future<HoroscopeResult> shiftedResult({
    required HoroscopeResult current,
    required int prashnaNumber,
  }) async {
    final currentLon = current.lagnamResult.longitude;
    if (currentLon == null) {
      throw StateError('Current lagna longitude is required for Prasannam.');
    }

    final prasnaLon = prasannamLongitude(
      currentLagnaLongitude: currentLon,
      prashnaNumber: prashnaNumber,
    );
    final lagnam = LagnamCalculationResult(
      signName: ZodiacSign.nameForLongitude(prasnaLon),
      degree: ZodiacSign.degreeInSign(prasnaLon),
      longitude: prasnaLon,
    );

    final rasiChart = _rasiChartGenerator.generate(
      lagnam: lagnam,
      planets: current.planetResult,
    );
    final navamsaResult = await _navamsaCalculator.calculate(
      lagnam: lagnam,
      planets: current.planetResult,
    );
    final navamsaChart = _navamsaChartGenerator.generate(
      navamsa: navamsaResult,
      planets: current.planetResult,
    );

    return HoroscopeResult(
      clientName: current.clientName,
      dateOfBirth: current.dateOfBirth,
      birthPlace: current.birthPlace,
      lagnam: lagnam.signName,
      nakshatra: current.nakshatra,
      lagnamResult: lagnam,
      planetResult: current.planetResult,
      rasiChart: rasiChart,
      navamsaResult: navamsaResult,
      navamsaChart: navamsaChart,
      nakshatraResult: current.nakshatraResult,
      dashaResult: current.dashaResult,
    );
  }

  static double _normalize(double degrees) {
    var value = degrees % 360;
    if (value < 0) {
      value += 360;
    }
    return value;
  }
}
