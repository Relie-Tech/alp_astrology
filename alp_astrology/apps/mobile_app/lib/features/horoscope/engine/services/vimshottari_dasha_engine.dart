import '../utils/dasha_duration.dart';

import '../utils/nakshatra.dart';

import '../utils/vimshottari_rules.dart';

import '../models/dasha_balance_at_birth.dart';

import '../models/dasha_balance_remaining.dart';

import '../models/dasha_timeline.dart';

import '../models/mahadasha.dart';



/// Vimshottari dasha calculation from Moon longitude and birth date.

class VimshottariDashaEngine {

  /// Creates [VimshottariDashaEngine].

  const VimshottariDashaEngine();



  static const List<String> lords = VimshottariRules.lords;

  static const List<double> lordYears = VimshottariRules.lordYears;



  static const double nakshatraSpanDegrees = Nakshatra.spanDegrees;

  static const double daysPerYear = VimshottariRules.daysPerYear;

  static const int timelineCycles = 2;



  /// Calculates Vimshottari dasha output.

  ({

    Mahadasha currentMahadasha,

    DashaBalanceAtBirth balanceAtBirth,

    DashaBalanceRemaining balanceRemaining,

    DashaTimeline timeline,

  }) calculate({

    required double moonLongitude,

    required String nakshatraName,

    required DateTime birthDate,

    DateTime? referenceDate,

  }) {

    final nakshatraIndex = Nakshatra.names.indexOf(nakshatraName);

    if (nakshatraIndex < 0) {

      throw ArgumentError.value(

        nakshatraName,

        'nakshatraName',

        'Unknown nakshatra.',

      );

    }



    final normalizedMoon = _normalizeDegrees(moonLongitude);

    final computedIndex =

        (normalizedMoon / nakshatraSpanDegrees).floor() % Nakshatra.names.length;

    if (computedIndex != nakshatraIndex) {

      throw ArgumentError(

        'Moon longitude does not match nakshatra $nakshatraName.',

      );

    }



    final offsetInNakshatra =

        normalizedMoon - (nakshatraIndex * nakshatraSpanDegrees);

    final birthLordIndex = nakshatraIndex % lords.length;

    final birthLord = lords[birthLordIndex];

    final birthLordYears = lordYears[birthLordIndex];

    final balanceYears = birthLordYears *

        (nakshatraSpanDegrees - offsetInNakshatra) /

        nakshatraSpanDegrees;

    final balanceParts = DashaDuration.decomposeYears(balanceYears);



    final balanceAtBirth = DashaBalanceAtBirth(

      lord: birthLord,

      years: balanceYears,

      yearsPart: balanceParts.years,

      monthsPart: balanceParts.months,

      daysPart: balanceParts.days,

    );



    final mahadashas = _buildTimeline(

      birthDate: birthDate,

      startLordIndex: birthLordIndex,

      firstPeriodYears: balanceYears,

    );



    final timeline = DashaTimeline(mahadashas: mahadashas);

    final activeDate = referenceDate ?? DateTime.now();

    final currentMahadasha = timeline.mahadashaAt(activeDate);

    if (currentMahadasha == null) {

      throw StateError('No mahadasha found for reference date $activeDate.');

    }



    final remainingDays =

        currentMahadasha.endAt.difference(activeDate).inDays.clamp(0, 1 << 30);

    final remainingYears = remainingDays / daysPerYear;

    final remainingParts = DashaDuration.decomposeDays(remainingDays);

    final balanceRemaining = DashaBalanceRemaining(

      lord: currentMahadasha.lord,

      years: remainingYears,

      yearsPart: remainingParts.years,

      monthsPart: remainingParts.months,

      daysPart: remainingParts.days,

    );



    return (

      currentMahadasha: currentMahadasha,

      balanceAtBirth: balanceAtBirth,

      balanceRemaining: balanceRemaining,

      timeline: timeline,

    );

  }



  List<Mahadasha> _buildTimeline({

    required DateTime birthDate,

    required int startLordIndex,

    required double firstPeriodYears,

  }) {

    final periods = <Mahadasha>[];

    var lordIndex = startLordIndex;

    var periodStart = birthDate;

    var isFirstPeriod = true;



    for (var cycle = 0; cycle < timelineCycles; cycle++) {

      for (var step = 0; step < lords.length; step++) {

        final durationYears =

            isFirstPeriod ? firstPeriodYears : lordYears[lordIndex];

        final periodEnd = VimshottariRules.addYears(periodStart, durationYears);



        periods.add(

          Mahadasha(

            lord: lords[lordIndex],

            startAt: periodStart,

            endAt: periodEnd,

            durationYears: durationYears,

          ),

        );



        periodStart = periodEnd;

        lordIndex = (lordIndex + 1) % lords.length;

        isFirstPeriod = false;

      }

    }



    return periods;

  }



  static double _normalizeDegrees(double degrees) {

    var normalized = degrees % 360;

    if (normalized < 0) {

      normalized += 360;

    }

    return normalized;

  }

}


