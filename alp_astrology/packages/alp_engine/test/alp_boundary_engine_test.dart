import 'package:alp_engine/src/exceptions/calculation_precision_exception.dart';
import 'package:alp_engine/src/models/alp_boundary_config.dart';
import 'package:alp_engine/src/models/alp_boundary_constants.dart';
import 'package:alp_engine/src/models/alp_calculation_config.dart';
import 'package:alp_engine/src/models/alp_calibration.dart';
import 'package:alp_engine/src/models/alp_time_window.dart';
import 'package:alp_engine/src/models/ayanamsa_type.dart';
import 'package:alp_engine/src/services/age_calculation_service.dart';
import 'package:alp_engine/src/services/alp_boundary_engine.dart';
import 'package:alp_engine/src/services/alp_progression_service.dart';
import 'package:alp_engine/src/services/alp_velocity_calculator.dart';
import 'package:alp_engine/src/utils/nakshatra_resolver.dart';
import 'package:alp_engine/src/utils/alp_timezone_handler.dart';
import 'support/alp_boundary_test_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweph/sweph.dart';

const _engine = AlpBoundaryEngine();

void main() {
  group('AlpCalculationConfig', () {
    test('defaults to Lahiri ayanamsa with zero sidereal offset', () {
      const config = AlpCalculationConfig();
      expect(config.ayanamsaType, AyanamsaType.lahiri);
      expect(config.ayanamsaType.siderealMode, SiderealMode.SE_SIDM_LAHIRI);
      expect(config.siderealCalibration.offsetArcseconds, 0);
    });
  });

  group('AlpBoundaryConstants', () {
    test('uses frozen Lahiri ayanamsa and IST display zone', () {
      expect(
        AlpBoundaryConstants.ayanamsaMode,
        SiderealMode.SE_SIDM_LAHIRI,
      );
      expect(AlpBoundaryConstants.displayTimezoneId, 'Asia/Kolkata');
      expect(AlpBoundaryConstants.displayTimezoneOffsetHours, 5.5);
      expect(AlpBoundaryConfig.defaults.siderealMode, SiderealMode.SE_SIDM_LAHIRI);
    });
  });

  group('AlpBoundaryEngine.checkPrecisionDrift', () {
    test('passes when delta is within tolerance', () {
      expect(
        () => _engine.checkPrecisionDrift(
          inputLagnaLongitude: 100,
          calculatedLagnaLongitude: 100.00005,
        ),
        returnsNormally,
      );
    });

    test('throws CalculationPrecisionException when delta exceeds tolerance', () {
      expect(
        () => _engine.checkPrecisionDrift(
          inputLagnaLongitude: 100,
          calculatedLagnaLongitude: 100.001,
        ),
        throwsA(isA<CalculationPrecisionException>()),
      );
    });
  });

  group('AlpBoundaryEngine.calculateProgression', () {
    test('rejects non-finite birth lagna', () {
      expect(
        () => _engine.calculateProgression(
          birthLagnaLongitude: double.nan,
          birthDateTime: DateTime(2000, 1, 1),
          eventLocalDateTime: DateTime(2000, 1, 2),
        ),
        throwsArgumentError,
      );
    });

    test('uses injected lagna without modification', () {
      final birth = DateTime(1999, 7, 16, 16, 24, 0);
      final event = DateTime(2026, 4, 19, 11, 42, 24);
      final lagna = alpReferenceJul1999Kettai4LagnaLongitude();

      final progression = _engine.calculateProgression(
        birthLagnaLongitude: lagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      expect(progression.birthLagnaLongitude, lagna);
      expect(progression.alpCurrentLongitude, isNot(equals(lagna)));
    });
  });

  group('AlpTimezoneHandler', () {
    test('UTC anchor round-trip preserves IST wall clock', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 6, 30, 21, 32, 48);
      final elapsed = AlpTimezoneHandler.elapsedSecondsBetween(
        birthLocal: birth,
        eventLocal: event,
      );
      final restored = AlpTimezoneHandler.localFromBirthUtcAnchor(
        birthLocal: birth,
        elapsedSecondsFromBirth: elapsed,
      );
      expect(restored, event);
    });

    test('uses wall-clock components regardless of DateTime.isUtc flag', () {
      final birthWall = DateTime.utc(1974, 12, 26, 9, 20, 0);
      final eventWall = DateTime.utc(2026, 6, 30, 21, 32, 48);
      final birthNaive = DateTime(1974, 12, 26, 9, 20, 0);
      final eventNaive = DateTime(2026, 6, 30, 21, 32, 48);

      final fromUtcFlag = AlpTimezoneHandler.elapsedSecondsBetween(
        birthLocal: birthWall,
        eventLocal: eventWall,
      );
      final fromNaive = AlpTimezoneHandler.elapsedSecondsBetween(
        birthLocal: birthNaive,
        eventLocal: eventNaive,
      );

      expect(fromUtcFlag, fromNaive);
    });
  });

  group('AlpProgressionService', () {
    test('one nakshatra pada spans 1y 1m 10d at 3°20′ per pada', () {
      final birth = DateTime(2000, 1, 1, 12, 0, 0);
      const ageService = AgeCalculationService();
      final start = AlpProgressionService.momentAtProgressionDegrees(
        birthDateTime: birth,
        progressionDegrees: 0,
      );
      final end = AlpProgressionService.dateTimeAfterArc(
        anchor: start,
        degrees: AlpPadaConstants.spanDegrees,
        ageService: ageService,
      );
      final spanDays = end.difference(start).inDays;
      expect(spanDays, closeTo(405, 3));
    });
  });

  group('AlpPadaConstants', () {
    test('one pada equals 3°20′ and zodiac has 108 padas', () {
      expect(AlpPadaConstants.spanDegrees, closeTo(360 / 108, 1e-9));
      expect(AlpPadaConstants.padasPerCircle, 108);
      expect(AlpPadaConstants.padasPerCircle * AlpPadaConstants.spanDegrees, 360);
    });
  });

  group('AlpRashiConstants', () {
    test('nine padas span one 30-degree rashi', () {
      expect(
        AlpPadaConstants.spanDegrees * AlpRashiConstants.padasPerRashi,
        AlpRashiConstants.spanDegrees,
      );
    });
  });

  group('AlpBoundaryEngine', () {
    test('Jul-1999 Kettai pada uses calendar-age progression', () async {
      final birth = DateTime(1999, 7, 16, 16, 24, 0);
      final lagna = alpReferenceJul1999Kettai4LagnaLongitude();
      final epoch = _engine.buildJulianEpoch(
        birthLagnaLongitude: lagna,
        birthLocalDateTime: birth,
        latitude: alpReferenceJul1999Latitude,
        longitude: alpReferenceJul1999Longitude,
        timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
      );

      final window = await _engine.calculateBoundaries(
        birthLagnaLongitude: lagna,
        epoch: epoch,
        eventLocalDateTime: birth,
        birthDateTime: birth,
      );

      expect(window.padaIndex, 71);
      expect(window.padaStartLongitude, closeTo(236 + 40 / 60, 1e-6));
      expect(window.padaEndLongitude, closeTo(240, 1e-6));
      expect(window.eventDateTime, birth);
      expect(window.startTime.isBefore(birth), isTrue);
      expect(window.endTime.isAfter(birth), isTrue);
      expect(window.padaSpanSeconds / 86400.0, closeTo(405, 3));
    });

    test('pada end equals next pada start in rashi timeline chain', () async {
      final birth = DateTime(1999, 7, 16, 16, 24, 0);
      final event = DateTime(2026, 4, 19, 11, 42, 24);
      final lagna = alpReferenceJul1999Kettai4LagnaLongitude();
      final epoch = _engine.buildJulianEpoch(
        birthLagnaLongitude: lagna,
        birthLocalDateTime: birth,
        latitude: alpReferenceJul1999Latitude,
        longitude: alpReferenceJul1999Longitude,
        timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
      );

      final window = await _engine.calculateBoundaries(
        birthLagnaLongitude: lagna,
        epoch: epoch,
        eventLocalDateTime: event,
        birthDateTime: birth,
      );

      for (var index = 0; index < window.rashiTimeline.length - 1; index++) {
        expect(
          window.rashiTimeline[index].endTime,
          window.rashiTimeline[index + 1].startTime,
        );
      }

      final rashiSpanDays = window.rashiSpanSeconds / 86400;
      expect(rashiSpanDays, closeTo(3645, 15));
      for (final slot in window.rashiTimeline) {
        final spanDays =
            slot.endTime.difference(slot.startTime).inSeconds / 86400;
        expect(spanDays, closeTo(405, 5));
      }
    });

    test('active pada produces distinct start and end clock signatures', () async {
      final birth = DateTime(1999, 7, 16, 16, 24, 0);
      final event = DateTime(2026, 4, 19, 11, 42, 24);
      final lagna = alpReferenceJul1999Kettai4LagnaLongitude();
      final epoch = _engine.buildJulianEpoch(
        birthLagnaLongitude: lagna,
        birthLocalDateTime: birth,
        latitude: alpReferenceJul1999Latitude,
        longitude: alpReferenceJul1999Longitude,
        timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
      );

      final window = await _engine.calculateBoundaries(
        birthLagnaLongitude: lagna,
        epoch: epoch,
        eventLocalDateTime: event,
        birthDateTime: birth,
      );

      expect(window.endTime.isAfter(window.startTime), isTrue);
      expect(window.elapsed.totalSeconds, greaterThan(0));
      expect(window.remaining.totalSeconds, greaterThan(0));
      expect(window.startTime, isNot(equals(window.endTime)));
      final progressionAtEvent = AlpProgressionService.progressionDegreesBetween(
        birthDateTime: birth,
        moment: event,
      );
      final arcInsidePada = AlpVelocityCalculator.forwardArcDegrees(
        fromLongitude: window.padaStartLongitude,
        toLongitude: AlpProgressionService.alpLongitudeAt(
          birthLagnaLongitude: lagna,
          birthDateTime: birth,
          moment: event,
        ),
      );
      final expectedEnd = AlpProgressionService.momentAtProgressionDegrees(
        birthDateTime: birth,
        progressionDegrees:
            progressionAtEvent - arcInsidePada + AlpPadaConstants.spanDegrees,
      );
      expect(window.endTime, equals(expectedEnd));
    });

    test('birth at pada start keeps startTime at birth when ALP is on boundary', () async {
      final moment = DateTime(2026, 6, 30, 17, 15, 0);
      const lagna = 0.0;
      final epoch = _engine.buildJulianEpoch(
        birthLagnaLongitude: lagna,
        birthLocalDateTime: moment,
        latitude: alpReferenceJul1999Latitude,
        longitude: alpReferenceJul1999Longitude,
        timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
      );

      final window = await _engine.calculateBoundaries(
        birthLagnaLongitude: lagna,
        epoch: epoch,
        eventLocalDateTime: moment,
        birthDateTime: moment,
      );

      expect(window.padaIndex, 0);
      expect(window.padaStartLongitude, 0);
      expect(window.startTime, moment);
      expect(window.elapsed.totalSeconds, 0);
    });

    test('ALP longitude increases with later event instants', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final later = DateTime(2026, 6, 29, 17, 39, 59);
      const lagna = 270.0;
      final earlierLon = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: lagna,
        birthDateTime: birth,
        moment: birth,
      );
      final laterLon = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: lagna,
        birthDateTime: birth,
        moment: later,
      );

      expect(laterLon, isNot(equals(earlierLon)));
      expect(later.isAfter(birth), isTrue);
    });

    test('calendar-age progression resolves Punarvasu pada for long-span charts', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 6, 30, 21, 32, 48);
      const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;

      final alpLongitude = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        moment: event,
      );
      final nakshatra = NakshatraResolver.resolve(alpLongitude);

      expect(nakshatra.name, 'Punarvasu');
      expect(nakshatra.pada, 3);
      expect(alpLongitude, closeTo(86.8, 1.5));
    });

    test('Dec-1974 Makara lagna Punarvasu 3 pada matches legacy date range', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 6, 30, 21, 32, 48);
      const birthLagna = 270 + 22 + 16 / 60 + 59 / 3600;
      final window = _engine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      final nakshatra = NakshatraResolver.resolve(
        AlpProgressionService.alpLongitudeAt(
          birthLagnaLongitude: birthLagna,
          birthDateTime: birth,
          moment: event,
        ),
      );
      expect(nakshatra.name, 'Punarvasu');
      expect(nakshatra.pada, 3);
      expect(window.padaStartLongitude, closeTo(86 + 40 / 60, 1e-6));
      final progressionAtEvent = AlpProgressionService.progressionDegreesBetween(
        birthDateTime: birth,
        moment: event,
      );
      final alpAtEvent = AlpProgressionService.alpLongitudeAt(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        moment: event,
      );
      final progressionAtPadaStart = progressionAtEvent -
          AlpVelocityCalculator.forwardArcDegrees(
            fromLongitude: window.padaStartLongitude,
            toLongitude: alpAtEvent,
          );
      expect(
        window.startTime,
        AlpProgressionService.momentAtProgressionDegrees(
          birthDateTime: birth,
          progressionDegrees: progressionAtPadaStart,
        ),
      );
      expect(
        window.endTime,
        AlpProgressionService.momentAtProgressionDegrees(
          birthDateTime: birth,
          progressionDegrees:
              progressionAtPadaStart + AlpPadaConstants.spanDegrees,
        ),
      );
      expect(window.startTime.year, 2026);
      expect(window.startTime.month, 6);
      expect(window.startTime.day, closeTo(11, 1));
      expect(window.padaSpanSeconds / 86400.0, closeTo(405, 3));
    });

    test('Dec-1974 Makara lagna keeps pada dates after birth not in 1800s', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final event = DateTime(2026, 6, 30, 21, 32, 48);
      final makaraLagna = 270 + 22.3;
      final window = _engine.calculateBoundariesSync(
        birthLagnaLongitude: makaraLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      expect(window.rashiIndex, 2);
      expect(window.startTime.isAfter(birth), isTrue);
      expect(window.endTime.isAfter(event), isTrue);
      expect(window.startTime.year, greaterThan(2000));
      expect(window.endTime.year, greaterThan(2000));
      expect(window.rashiStartTime.year, greaterThan(2000));
      expect(window.rashiEndTime.year, greaterThan(2000));
      for (final slot in window.rashiTimeline) {
        expect(slot.startTime.isAfter(birth), isTrue);
        expect(slot.endTime.isAfter(slot.startTime), isTrue);
      }
    });

    test('naive DateTime.difference differs from UTC-anchored elapsed seconds', () {
      final birth = DateTime(1974, 12, 26, 9, 20, 0);
      final eventUtcMarked = DateTime.utc(2026, 6, 30, 21, 32, 48);
      final naiveElapsed = eventUtcMarked.difference(birth).inSeconds;
      final anchoredElapsed = AlpTimezoneHandler.elapsedSecondsBetween(
        birthLocal: birth,
        eventLocal: eventUtcMarked,
      );
      expect(naiveElapsed, isNot(equals(anchoredElapsed)));
    });
  });
}

String _clock(DateTime moment) =>
    '${moment.hour.toString().padLeft(2, '0')}:'
    '${moment.minute.toString().padLeft(2, '0')}:'
    '${moment.second.toString().padLeft(2, '0')}';
