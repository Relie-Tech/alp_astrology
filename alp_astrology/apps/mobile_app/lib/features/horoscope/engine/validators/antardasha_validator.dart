import '../models/antardasha.dart';
import '../models/antardasha_timeline.dart';
import '../models/mahadasha_with_antardashas.dart';
import '../models/pratyantardasha.dart';
import '../models/pranadasha.dart';
import '../models/sookshmadasha.dart';
import '../utils/vimshottari_rules.dart';

/// Validation result for dasha hierarchy timelines.
class AntardashaValidationResult {
  /// Creates [AntardashaValidationResult].
  const AntardashaValidationResult({
    required this.isValid,
    required this.issues,
  });

  /// Whether the timeline passed all checks.
  final bool isValid;

  /// Human-readable validation issues.
  final List<String> issues;
}

/// Validates Vimshottari antardasha and pratyantardasha timelines.
class AntardashaValidator {
  const AntardashaValidator._();

  /// Validates [timeline] continuity, ordering, and duration sums.
  static AntardashaValidationResult validate(AntardashaTimeline timeline) {
    final issues = <String>[];

    for (final period in timeline.periods) {
      issues.addAll(_validateMahadashaPeriod(period));
    }

    return AntardashaValidationResult(
      isValid: issues.isEmpty,
      issues: issues,
    );
  }

  static List<String> _validateMahadashaPeriod(MahadashaWithAntardashas period) {
    final issues = <String>[];
    final mahadasha = period.mahadasha;
    final antardashas = period.antardashas;

    issues.addAll(
      _validateSubPeriods<Antardasha>(
        parentLabel: mahadasha.lord,
        childLabel: 'antardasha',
        parentStart: mahadasha.startAt,
        parentEnd: mahadasha.endAt,
        parentLord: mahadasha.lord,
        periods: antardashas,
        lordOf: (period) => period.lord,
        sequenceOf: (period) => period.sequence,
        startOf: (period) => period.startAt,
        endOf: (period) => period.endAt,
        pathOf: (period) => period.pathLabel,
      ),
    );

    for (final antardasha in antardashas) {
      issues.addAll(
        _validateSubPeriods<Pratyantardasha>(
          parentLabel: antardasha.pathLabel,
          childLabel: 'pratyantardasha',
          parentStart: antardasha.startAt,
          parentEnd: antardasha.endAt,
          parentLord: antardasha.lord,
          periods: antardasha.pratyantardashas,
          lordOf: (period) => period.lord,
          sequenceOf: (period) => period.sequence,
          startOf: (period) => period.startAt,
          endOf: (period) => period.endAt,
          pathOf: (period) => period.pathLabel,
        ),
      );

      for (final pratyantardasha in antardasha.pratyantardashas) {
        issues.addAll(
          _validateSubPeriods<Sookshmadasha>(
            parentLabel: pratyantardasha.pathLabel,
            childLabel: 'sookshmadasha',
            parentStart: pratyantardasha.startAt,
            parentEnd: pratyantardasha.endAt,
            parentLord: pratyantardasha.lord,
            periods: pratyantardasha.sookshmadashas,
            lordOf: (period) => period.lord,
            sequenceOf: (period) => period.sequence,
            startOf: (period) => period.startAt,
            endOf: (period) => period.endAt,
            pathOf: (period) => period.pathLabel,
          ),
        );

        for (final sookshmadasha in pratyantardasha.sookshmadashas) {
          issues.addAll(
            _validateSubPeriods<Pranadasha>(
              parentLabel: sookshmadasha.pathLabel,
              childLabel: 'pranadasha',
              parentStart: sookshmadasha.startAt,
              parentEnd: sookshmadasha.endAt,
              parentLord: sookshmadasha.lord,
              periods: sookshmadasha.pranadashas,
              lordOf: (period) => period.lord,
              sequenceOf: (period) => period.sequence,
              startOf: (period) => period.startAt,
              endOf: (period) => period.endAt,
              pathOf: (period) => period.pathLabel,
            ),
          );
        }
      }
    }

    return issues;
  }

  static List<String> _validateSubPeriods<T>({
    required String parentLabel,
    required String childLabel,
    required DateTime parentStart,
    required DateTime parentEnd,
    required String parentLord,
    required List<T> periods,
    required String Function(T period) lordOf,
    required int Function(T period) sequenceOf,
    required DateTime Function(T period) startOf,
    required DateTime Function(T period) endOf,
    required String Function(T period) pathOf,
  }) {
    final issues = <String>[];

    if (periods.length != VimshottariRules.lords.length) {
      issues.add(
        '$parentLabel must contain ${VimshottariRules.lords.length} '
        '$childLabel periods, found ${periods.length}.',
      );
      return issues;
    }

    if (startOf(periods.first) != parentStart) {
      issues.add('$parentLabel $childLabel periods must start at parent start.');
    }

    if (endOf(periods.last) != parentEnd) {
      issues.add('$parentLabel $childLabel periods must end at parent end.');
    }

    for (var index = 0; index < periods.length; index++) {
      final period = periods[index];
      final expectedLord =
          VimshottariRules.lordAtOffset(VimshottariRules.indexOf(parentLord), index);

      if (lordOf(period) != expectedLord) {
        issues.add(
          '$parentLabel $childLabel ${index + 1} expected $expectedLord, '
          'found ${lordOf(period)}.',
        );
      }

      if (sequenceOf(period) != index + 1) {
        issues.add(
          '${pathOf(period)} has invalid sequence ${sequenceOf(period)}.',
        );
      }

      if (index > 0 && endOf(periods[index - 1]) != startOf(period)) {
        issues.add(
          'Gap between ${pathOf(periods[index - 1])} and ${pathOf(period)}.',
        );
      }
    }

    final expectedMicroseconds =
        parentEnd.difference(parentStart).inMicroseconds.abs();
    final actualMicroseconds = periods
        .map(
          (period) =>
              endOf(period).difference(startOf(period)).inMicroseconds.abs(),
        )
        .fold<int>(0, (sum, micros) => sum + micros);

    if ((actualMicroseconds - expectedMicroseconds).abs() >
        Duration.microsecondsPerSecond) {
      issues.add(
        '$parentLabel $childLabel durations do not sum to parent length.',
      );
    }

    return issues;
  }
}
