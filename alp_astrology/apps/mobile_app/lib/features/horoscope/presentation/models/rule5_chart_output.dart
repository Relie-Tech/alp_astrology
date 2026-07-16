import '../mappers/astrology_display_mapper.dart';
import 'chart_data.dart';

/// One row below Rule 5 — planet in an ALP bhava and its lordship bhavas.
class Rule5BhavaPlanetSummary {
  const Rule5BhavaPlanetSummary({
    required this.bhavaNumber,
    required this.planetName,
    required this.adhipathyBhavas,
    this.isRetrograde = false,
  });

  final int bhavaNumber;
  final String planetName;
  final List<int> adhipathyBhavas;
  final bool isRetrograde;

  String displayLine({required bool isEnglish}) {
    final planetLabel = AstrologyDisplayMapper.planet(
      planetName,
      isEnglish: isEnglish,
    );
    final lordshipLabel = adhipathyBhavas.join(', ');
    final retroPrefix = isRetrograde ? '^ ' : '';

    if (isEnglish) {
      return '$retroPrefix$planetLabel in ${_ordinalHouseEn(bhavaNumber)} house — $lordshipLabel lordship';
    }
    return '$bhavaNumberல் $retroPrefix$planetLabel — $lordshipLabel ஆதிபதியம்';
  }

  static String _ordinalHouseEn(int n) {
    final mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 13) {
      return '${n}th';
    }
    switch (n % 10) {
      case 1:
        return '${n}st';
      case 2:
        return '${n}nd';
      case 3:
        return '${n}rd';
      default:
        return '${n}th';
    }
  }
}

/// Rule 5 chart plus lordship summary lines for bhavas 6 / 8 / 10 / 12.
class Rule5ChartOutput {
  const Rule5ChartOutput({
    required this.chartData,
    required this.summaries,
  });

  final ChartData chartData;
  final List<Rule5BhavaPlanetSummary> summaries;
}
