import '../models/antardasha.dart';
import '../models/antardasha_timeline.dart';
import '../models/dasha_timeline.dart';
import '../models/mahadasha.dart';
import '../models/mahadasha_with_antardashas.dart';
import '../models/pratyantardasha.dart';
import '../models/pranadasha.dart';
import '../models/sookshmadasha.dart';
import '../utils/vimshottari_rules.dart';

/// Generates Vimshottari antardashas and pratyantardashas for a timeline.
class VimshottariAntardashaEngine {
  /// Creates [VimshottariAntardashaEngine].
  const VimshottariAntardashaEngine();

  /// Builds nested dasha periods for all mahadashas in [timeline].
  AntardashaTimeline generate({
    required DashaTimeline timeline,
    DateTime? referenceDate,
  }) {
    final occurrenceByLord = <String, int>{};
    final periods = <MahadashaWithAntardashas>[];

    for (final mahadasha in timeline.mahadashas) {
      final occurrence = (occurrenceByLord[mahadasha.lord] ?? 0) + 1;
      occurrenceByLord[mahadasha.lord] = occurrence;

      periods.add(
        MahadashaWithAntardashas(
          mahadasha: mahadasha,
          antardashas: _buildAntardashas(mahadasha),
          occurrence: occurrence,
        ),
      );
    }

    final antardashaTimeline = AntardashaTimeline(periods: periods);
    final activeDate = referenceDate ?? DateTime.now();
    if (antardashaTimeline.antardashaAt(activeDate) == null &&
        timeline.mahadashas.isNotEmpty) {
      throw StateError('No antardasha found for reference date $activeDate.');
    }

    return antardashaTimeline;
  }

  /// Resolves the antardasha active on [referenceDate].
  Antardasha currentAntardasha({
    required AntardashaTimeline timeline,
    DateTime? referenceDate,
  }) {
    final activeDate = referenceDate ?? DateTime.now();
    final current = timeline.antardashaAt(activeDate);
    if (current == null) {
      throw StateError('No antardasha found for reference date $activeDate.');
    }
    return current;
  }

  /// Resolves the pratyantardasha active on [referenceDate].
  Pratyantardasha currentPratyantardasha({
    required AntardashaTimeline timeline,
    DateTime? referenceDate,
  }) {
    final activeDate = referenceDate ?? DateTime.now();
    final current = timeline.pratyantardashaAt(activeDate);
    if (current == null) {
      throw StateError(
        'No pratyantardasha found for reference date $activeDate.',
      );
    }
    return current;
  }

  /// Resolves the sookshma dasha active on [referenceDate].
  Sookshmadasha currentSookshmadasha({
    required AntardashaTimeline timeline,
    DateTime? referenceDate,
  }) {
    final activeDate = referenceDate ?? DateTime.now();
    final current = timeline.sookshmadashaAt(activeDate);
    if (current == null) {
      throw StateError(
        'No sookshma dasha found for reference date $activeDate.',
      );
    }
    return current;
  }

  /// Resolves the prana dasha active on [referenceDate].
  Pranadasha currentPranadasha({
    required AntardashaTimeline timeline,
    DateTime? referenceDate,
  }) {
    final activeDate = referenceDate ?? DateTime.now();
    final current = timeline.pranadashaAt(activeDate);
    if (current == null) {
      throw StateError(
        'No prana dasha found for reference date $activeDate.',
      );
    }
    return current;
  }

  List<Antardasha> _buildAntardashas(Mahadasha mahadasha) {
    return _buildLordPeriods<Antardasha>(
      parentLord: mahadasha.lord,
      parentStart: mahadasha.startAt,
      parentEnd: mahadasha.endAt,
      parentDurationYears: mahadasha.durationYears,
      build: ({
        required lord,
        required sequence,
        required startAt,
        required endAt,
        required durationYears,
      }) {
        return Antardasha(
          lord: lord,
          mahadashaLord: mahadasha.lord,
          sequence: sequence,
          startAt: startAt,
          endAt: endAt,
          durationYears: durationYears,
          pratyantardashas: _buildPratyantardashas(
            mahadashaLord: mahadasha.lord,
            antardashaLord: lord,
            antardashaStart: startAt,
            antardashaEnd: endAt,
            antardashaDurationYears: durationYears,
          ),
        );
      },
    );
  }

  List<Pratyantardasha> _buildPratyantardashas({
    required String mahadashaLord,
    required String antardashaLord,
    required DateTime antardashaStart,
    required DateTime antardashaEnd,
    required double antardashaDurationYears,
  }) {
    return _buildLordPeriods<Pratyantardasha>(
      parentLord: antardashaLord,
      parentStart: antardashaStart,
      parentEnd: antardashaEnd,
      parentDurationYears: antardashaDurationYears,
      build: ({
        required lord,
        required sequence,
        required startAt,
        required endAt,
        required durationYears,
      }) {
        return Pratyantardasha(
          lord: lord,
          antardashaLord: antardashaLord,
          mahadashaLord: mahadashaLord,
          sequence: sequence,
          startAt: startAt,
          endAt: endAt,
          durationYears: durationYears,
          sookshmadashas: _buildSookshmadashas(
            mahadashaLord: mahadashaLord,
            antardashaLord: antardashaLord,
            pratyantardashaLord: lord,
            pratyantardashaStart: startAt,
            pratyantardashaEnd: endAt,
            pratyantardashaDurationYears: durationYears,
          ),
        );
      },
    );
  }

  List<Sookshmadasha> _buildSookshmadashas({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required DateTime pratyantardashaStart,
    required DateTime pratyantardashaEnd,
    required double pratyantardashaDurationYears,
  }) {
    return _buildLordPeriods<Sookshmadasha>(
      parentLord: pratyantardashaLord,
      parentStart: pratyantardashaStart,
      parentEnd: pratyantardashaEnd,
      parentDurationYears: pratyantardashaDurationYears,
      build: ({
        required lord,
        required sequence,
        required startAt,
        required endAt,
        required durationYears,
      }) {
        return Sookshmadasha(
          lord: lord,
          pratyantardashaLord: pratyantardashaLord,
          antardashaLord: antardashaLord,
          mahadashaLord: mahadashaLord,
          sequence: sequence,
          startAt: startAt,
          endAt: endAt,
          durationYears: durationYears,
          pranadashas: _buildPranadashas(
            mahadashaLord: mahadashaLord,
            antardashaLord: antardashaLord,
            pratyantardashaLord: pratyantardashaLord,
            sookshmaLord: lord,
            sookshmaStart: startAt,
            sookshmaEnd: endAt,
            sookshmaDurationYears: durationYears,
          ),
        );
      },
    );
  }

  List<Pranadasha> _buildPranadashas({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required String sookshmaLord,
    required DateTime sookshmaStart,
    required DateTime sookshmaEnd,
    required double sookshmaDurationYears,
  }) {
    return _buildLordPeriods<Pranadasha>(
      parentLord: sookshmaLord,
      parentStart: sookshmaStart,
      parentEnd: sookshmaEnd,
      parentDurationYears: sookshmaDurationYears,
      build: ({
        required lord,
        required sequence,
        required startAt,
        required endAt,
        required durationYears,
      }) {
        return Pranadasha(
          lord: lord,
          sookshmaLord: sookshmaLord,
          pratyantardashaLord: pratyantardashaLord,
          antardashaLord: antardashaLord,
          mahadashaLord: mahadashaLord,
          sequence: sequence,
          startAt: startAt,
          endAt: endAt,
          durationYears: durationYears,
        );
      },
    );
  }

  List<T> _buildLordPeriods<T>({
    required String parentLord,
    required DateTime parentStart,
    required DateTime parentEnd,
    required double parentDurationYears,
    required T Function({
      required String lord,
      required int sequence,
      required DateTime startAt,
      required DateTime endAt,
      required double durationYears,
    }) build,
  }) {
    final parentLordIndex = VimshottariRules.indexOf(parentLord);
    final periods = <T>[];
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
          : _cumulativeProportionalEnd(
              parentStart: parentStart,
              totalMicroseconds: totalMicroseconds,
              cumulativeFraction: cumulativeFraction,
            );

      periods.add(
        build(
          lord: lord,
          sequence: step + 1,
          startAt: periodStart,
          endAt: periodEnd,
          durationYears: durationYears,
        ),
      );

      periodStart = periodEnd;
    }

    return periods;
  }

  static DateTime _cumulativeProportionalEnd({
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
}
