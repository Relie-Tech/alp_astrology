import 'package:alp_engine/alp_engine.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';

/// Centered identity block above the rasi chart (name, birth, age at event).
abstract final class HoroscopeChartsSummaryMapper {
  static const _ageService = AgeCalculationService();
  static final DateFormat _birthDateFormat = DateFormat('d-M-yyyy');
  static final DateFormat _birthTimeFormat = DateFormat('H:m:s');

  /// One centered line per entry — name/birth/place, then age at [eventMoment].
  static List<String> lines({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
  }) {
    final birthMoment = birthDetails.dateTimeOfBirth;
    final age = _ageService.calculate(
      birthDateTime: birthMoment,
      currentDateTime: eventMoment,
    );

    final date = _birthDateFormat.format(birthMoment);
    final time = _birthTimeFormat.format(birthMoment);
    final place = birthDetails.city.trim().toUpperCase();
    final years = age.years.toString().padLeft(2, '0');
    final months = age.months.toString().padLeft(2, '0');
    final days = age.days.toString().padLeft(2, '0');

    if (isEnglish) {
      return <String>[
        'Name  ${result.clientName}, $date $time, $place',
        'Age: ${years}y ${months}m ${days}d,',
      ];
    }

    return <String>[
      'பெயர்  ${result.clientName}, $date $time, $place',
      'வயது: ${years}ஆ ${months}மா ${days}நா',
    ];
  }
}
