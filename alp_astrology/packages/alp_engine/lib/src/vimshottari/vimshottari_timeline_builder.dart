import '../utils/nakshatra_resolver.dart';
import 'models/dasha_period.dart';
import 'vimshottari_rules.dart';

/// Builds Vimshottari mahadasha and nested sub-period timelines.
abstract final class VimshottariTimelineBuilder {
  static const double nakshatraSpanDegrees = 360 / 27;
  static const int timelineCycles = 2;

  static VimshottariTimeline build({
    required double moonLongitude,
    required DateTime birthDate,
  }) {
    final resolved = NakshatraResolver.resolve(moonLongitude);
    final normalizedMoon = _normalize(moonLongitude);
    final offsetInNakshatra =
        normalizedMoon - (resolved.index * nakshatraSpanDegrees);
    final birthLordIndex = resolved.index % VimshottariRules.lords.length;
    final birthLordYears = VimshottariRules.lordYears[birthLordIndex];
    final balanceYears = birthLordYears *
        (nakshatraSpanDegrees - offsetInNakshatra) /
        nakshatraSpanDegrees;

    final mahadashas = _buildMahadashas(
      birthDate: birthDate,
      startLordIndex: birthLordIndex,
      firstPeriodYears: balanceYears,
    );

    final nested = <DashaPeriod>[
      for (final mahadasha in mahadashas)
        DashaPeriod(
          lord: mahadasha.lord,
          startAt: mahadasha.startAt,
          endAt: mahadasha.endAt,
          durationYears: mahadasha.durationYears,
          sequence: mahadasha.sequence,
          children: _buildChildren(mahadasha),
        ),
    ];

    return VimshottariTimeline(mahadashas: nested);
  }

  static List<DashaPeriod> _buildMahadashas({
    required DateTime birthDate,
    required int startLordIndex,
    required double firstPeriodYears,
  }) {
    final periods = <DashaPeriod>[];
    var lordIndex = startLordIndex;
    var periodStart = birthDate;
    var isFirstPeriod = true;
    var sequence = 1;

    for (var cycle = 0; cycle < timelineCycles; cycle++) {
      for (var step = 0; step < VimshottariRules.lords.length; step++) {
        final durationYears =
            isFirstPeriod ? firstPeriodYears : VimshottariRules.lordYears[lordIndex];
        final periodEnd = VimshottariRules.addYears(periodStart, durationYears);

        periods.add(
          DashaPeriod(
            lord: VimshottariRules.lords[lordIndex],
            startAt: periodStart,
            endAt: periodEnd,
            durationYears: durationYears,
            sequence: sequence,
          ),
        );

        periodStart = periodEnd;
        lordIndex = (lordIndex + 1) % VimshottariRules.lords.length;
        isFirstPeriod = false;
        sequence++;
      }
    }

    return periods;
  }

  static List<DashaPeriod> _buildChildren(DashaPeriod parent) {
    return _buildLordPeriods(
      parentLord: parent.lord,
      parentStart: parent.startAt,
      parentEnd: parent.endAt,
      parentDurationYears: parent.durationYears,
      depth: 0,
    );
  }

  static const int _maxNestedDepth = 3;

  static List<DashaPeriod> _buildLordPeriods({
    required String parentLord,
    required DateTime parentStart,
    required DateTime parentEnd,
    required double parentDurationYears,
    required int depth,
  }) {
    final parentLordIndex = VimshottariRules.indexOf(parentLord);
    final periods = <DashaPeriod>[];
    var periodStart = parentStart;
    final totalMicroseconds = parentEnd.difference(parentStart).inMicroseconds;
    var cumulativeFraction = 0.0;

    for (var step = 0; step < VimshottariRules.lords.length; step++) {
      final lord = VimshottariRules.lordAtOffset(parentLordIndex, step);
      final durationYears = VimshottariRules.subPeriodYears(
        parentDurationYears: parentDurationYears,
        subLord: lord,
      );
      final isLast = step == VimshottariRules.lords.length - 1;
      cumulativeFraction += durationYears / parentDurationYears;
      final periodEnd = isLast
          ? parentEnd
          : _cumulativeEnd(
              parentStart: parentStart,
              totalMicroseconds: totalMicroseconds,
              cumulativeFraction: cumulativeFraction,
            );

      final period = DashaPeriod(
        lord: lord,
        startAt: periodStart,
        endAt: periodEnd,
        durationYears: durationYears,
        sequence: step + 1,
        children: depth < _maxNestedDepth
            ? _buildLordPeriods(
                parentLord: lord,
                parentStart: periodStart,
                parentEnd: periodEnd,
                parentDurationYears: durationYears,
                depth: depth + 1,
              )
            : const <DashaPeriod>[],
      );
      periods.add(period);
      periodStart = periodEnd;
    }

    return periods;
  }

  static DateTime _cumulativeEnd({
    required DateTime parentStart,
    required int totalMicroseconds,
    required double cumulativeFraction,
  }) {
    final clampedFraction = cumulativeFraction.clamp(0.0, 1.0);
    final micros = (totalMicroseconds * clampedFraction).round();
    return parentStart.add(
      Duration(microseconds: micros.clamp(0, totalMicroseconds)),
    );
  }

  static double _normalize(double degrees) {
    var normalized = degrees % 360;
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized;
  }
}
