import '../models/alp_ephemeris_context.dart';
import '../utils/angle_utils.dart';
import 'age_calculation_service.dart';
import 'alp_lagna_service.dart';
import 'alp_progression_service.dart';
import 'alp_velocity_calculator.dart';

/// Binary-searches wall-clock instants when ALP lagna crosses 3° boundaries.
///
/// Crossings are resolved by locating the calendar instant when cumulative
/// calendar-age progression matches the target arc — never by adding flat day
/// blocks or fixed intervals from birth.
class AlpBoundaryCrossingService {
  /// Creates [AlpBoundaryCrossingService].
  const AlpBoundaryCrossingService({
    AlpLagnaService lagnaService = const AlpLagnaService(),
    AgeCalculationService ageService = const AgeCalculationService(),
  })  : _lagnaService = lagnaService,
        _ageService = ageService;

  final AlpLagnaService _lagnaService;
  final AgeCalculationService _ageService;

  /// Nominal pada span used only to bracket search windows (~405 days).
  static const int _nominalPadaSeconds = 405 * 86400;

  /// Maximum search horizon (~120 padas).
  static const int _maxSearchSeconds = _nominalPadaSeconds * 120;

  /// Last crossing of [boundaryLongitude] at or before [beforeMoment].
  DateTime crossingAtOrBefore({
    required AlpEphemerisContext context,
    required double boundaryLongitude,
    required DateTime beforeMoment,
  }) {
    final boundary = AngleUtils.normalizeLongitude(boundaryLongitude);
    final lonAtEvent = _lagnaService.longitudeAt(
      context: context,
      moment: beforeMoment,
    );
    final arcInsidePada = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: boundary,
      toLongitude: lonAtEvent,
    );

    if (arcInsidePada <= 0) {
      return beforeMoment;
    }

    final progAtEvent = _lagnaService.progressionDegreesBetween(
      birthDateTime: context.birthDateTime,
      moment: beforeMoment,
    );
    final targetProgression = progAtEvent - arcInsidePada;

    var searchFrom = beforeMoment.subtract(
      Duration(seconds: _nominalSecondsForArc(arcInsidePada)),
    );
    if (searchFrom.isBefore(context.birthDateTime)) {
      searchFrom = context.birthDateTime;
    }

    if (targetProgression < 0) {
      searchFrom = context.birthDateTime.subtract(
        const Duration(days: 365 * 120),
      );
    }

    return AlpProgressionService.dateTimeForProgressionDegrees(
      birthDateTime: context.birthDateTime,
      targetDegrees: targetProgression,
      searchFrom: searchFrom,
      searchTo: beforeMoment,
    );
  }

  /// First crossing of [boundaryLongitude] strictly after [afterMoment].
  ///
  /// When [anchorMoment] is supplied, the arc is measured from that anchor
  /// (typically the event instant) so pada end clocks drift from pada start.
  DateTime crossingAfter({
    required AlpEphemerisContext context,
    required double boundaryLongitude,
    required DateTime afterMoment,
    DateTime? anchorMoment,
  }) {
    final boundary = AngleUtils.normalizeLongitude(boundaryLongitude);
    final anchor = anchorMoment ?? afterMoment;
    final lonAtAnchor = _lagnaService.longitudeAt(
      context: context,
      moment: anchor,
    );
    final arcNeeded = AlpVelocityCalculator.forwardArcDegrees(
      fromLongitude: lonAtAnchor,
      toLongitude: boundary,
    );

    if (arcNeeded <= 0) {
      return afterMoment.add(const Duration(seconds: 1));
    }

    final progAtAnchor = _lagnaService.progressionDegreesBetween(
      birthDateTime: context.birthDateTime,
      moment: anchor,
    );
    final targetProgression = progAtAnchor + arcNeeded;

    var searchTo = anchor.add(
      Duration(seconds: _nominalSecondsForArc(arcNeeded)),
    );
    _expandUpperBoundUntilProgressionReached(
      context: context,
      targetProgression: targetProgression,
      afterMoment: anchor,
      setSearchTo: (value) => searchTo = value,
    );

    return AlpProgressionService.dateTimeForProgressionDegrees(
      birthDateTime: context.birthDateTime,
      targetDegrees: targetProgression,
      searchFrom: anchor.add(const Duration(seconds: 1)),
      searchTo: searchTo,
    );
  }

  /// Chain-linked crossings for ordered [boundaryLongitudes].
  List<DateTime> chainLinkedCrossings({
    required AlpEphemerisContext context,
    required List<double> boundaryLongitudes,
    required DateTime anchorMoment,
  }) {
    if (boundaryLongitudes.isEmpty) {
      return const <DateTime>[];
    }

    final crossings = <DateTime>[];
    for (var index = 0; index < boundaryLongitudes.length; index++) {
      final boundary = AngleUtils.normalizeLongitude(
        boundaryLongitudes[index],
      );

      if (index == 0) {
        crossings.add(
          crossingAtOrBefore(
            context: context,
            boundaryLongitude: boundary,
            beforeMoment: anchorMoment,
          ),
        );
        continue;
      }

      final previous = crossings.last;
      final previousBoundary = AngleUtils.normalizeLongitude(
        boundaryLongitudes[index - 1],
      );

      if ((boundary - previousBoundary).abs() < 1e-9 ||
          (360 - (boundary - previousBoundary).abs()).abs() < 1e-9) {
        crossings.add(previous);
        continue;
      }

      crossings.add(
        crossingAfter(
          context: context,
          boundaryLongitude: boundary,
          afterMoment: previous,
        ),
      );
    }

    return crossings;
  }

  int _nominalSecondsForArc(double arcDegrees) {
    final scale = arcDegrees / AlpPadaConstants.spanDegrees;
    final seconds = (_nominalPadaSeconds * scale).ceil();
    return seconds.clamp(86400, _maxSearchSeconds);
  }

  void _expandUpperBoundUntilProgressionReached({
    required AlpEphemerisContext context,
    required double targetProgression,
    required DateTime afterMoment,
    required void Function(DateTime value) setSearchTo,
  }) {
    var cursor = afterMoment.add(
      Duration(seconds: _nominalSecondsForArc(AlpPadaConstants.spanDegrees)),
    );
    var guard = 0;

    while (guard < 24) {
      final prog = _lagnaService.progressionDegreesBetween(
        birthDateTime: context.birthDateTime,
        moment: cursor,
      );
      if (prog >= targetProgression) {
        setSearchTo(cursor);
        return;
      }
      cursor = cursor.add(const Duration(days: 30));
      guard++;
    }

    setSearchTo(cursor);
  }
}
