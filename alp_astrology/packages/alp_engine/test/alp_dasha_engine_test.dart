import 'package:alp_engine/src/models/alp_dasha_block.dart';
import 'package:alp_engine/src/models/alp_dasha_level.dart';
import 'package:alp_engine/src/models/alp_duration_breakdown.dart';
import 'package:alp_engine/src/models/alp_time_window.dart';
import 'package:alp_engine/src/services/alp_boundary_engine.dart';
import 'package:alp_engine/src/services/alp_dasha_engine.dart';
import 'support/alp_boundary_test_data.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AlpTimeWindow> _samplePadaWindow({DateTime? birth}) async {
  final moment = birth ?? DateTime(2026, 6, 30, 12, 0, 0);
  const boundary = AlpBoundaryEngine();
  const lagna = 0.0;
  final epoch = boundary.buildJulianEpoch(
    birthLagnaLongitude: lagna,
    birthLocalDateTime: moment,
    latitude: alpReferenceJul1999Latitude,
    longitude: alpReferenceJul1999Longitude,
    timezoneOffsetHours: alpReferenceJul1999TimezoneOffsetHours,
  );
  return boundary.calculateBoundaries(
    birthLagnaLongitude: lagna,
    epoch: epoch,
    eventLocalDateTime: moment,
    birthDateTime: moment,
  );
}

void main() {
  const dashaEngine = AlpDashaEngine();

  group('AlpDashaDurations', () {
    test('levels 1-4 divide evenly by nine', () {
      expect(AlpDashaDurations.pada.inDays, 405);
      expect(AlpDashaDurations.bhukti.inDays, 45);
      expect(AlpDashaDurations.antaram.inDays, 5);
      expect(AlpDashaDurations.sookshmam.inMinutes, 800);
      expect(
        AlpDashaDurations.pada.inSeconds,
        AlpDashaDurations.bhukti.inSeconds * 9,
      );
      expect(
        AlpDashaDurations.bhukti.inSeconds,
        AlpDashaDurations.antaram.inSeconds * 9,
      );
      expect(
        AlpDashaDurations.antaram.inSeconds,
        AlpDashaDurations.sookshmam.inSeconds * 9,
      );
    });

    test('pranam matches 1 h 28 m 53.333 s', () {
      expect(AlpDashaDurations.pranam.inSeconds, 5333);
      expect(AlpDashaDurations.pranam.inMicroseconds % 1000000, 333333);
    });
  });

  group('AlpDashaEngine', () {
    test('root pada spans the full AlpTimeWindow', () async {
      final window = await _samplePadaWindow();
      final timeline = dashaEngine.generate(padaWindow: window);

      expect(timeline.padaIndex, window.padaIndex);
      expect(timeline.root.level, AlpDashaLevel.pada);
      expect(timeline.root.startTime, window.startTime);
      expect(timeline.root.endTime, window.endTime);
      expect(timeline.root.children, hasLength(9));
    });

    test('nine bhuktis each contain nine antarams', () async {
      final window = await _samplePadaWindow();
      final timeline = dashaEngine.generate(padaWindow: window);
      final nominalBhuktiMicros = AlpDashaDurations.bhukti.inMicroseconds;

      for (var index = 0; index < 8; index++) {
        final bhukti = timeline.root.children[index];
        expect(bhukti.level, AlpDashaLevel.bhukti);
        expect(bhukti.durationMicroseconds, nominalBhuktiMicros);
        expect(bhukti.children, hasLength(9));
      }

      final lastBhukti = timeline.root.children.last;
      expect(lastBhukti.endTime, timeline.root.endTime);
      expect(lastBhukti.children, hasLength(9));

      for (final bhukti in timeline.root.children) {
        final nominalAntaramMicros = AlpDashaDurations.antaram.inMicroseconds;
        for (var index = 0; index < 8; index++) {
          expect(
            bhukti.children[index].durationMicroseconds,
            nominalAntaramMicros,
          );
        }
        expect(bhukti.children.last.endTime, bhukti.endTime);
      }
    });

    test('sookshmam blocks use nominal durations with a flexible final slice', () async {
      final timeline = dashaEngine.generate(padaWindow: await _samplePadaWindow());
      final firstAntaram = timeline.root.children.first.children.first;
      final nominalSookshmamMicros = AlpDashaDurations.sookshmam.inMicroseconds;

      for (var index = 0; index < 8; index++) {
        expect(
          firstAntaram.children[index].durationMicroseconds,
          nominalSookshmamMicros,
        );
      }
      expect(firstAntaram.children.last.endTime, firstAntaram.endTime);

      final firstSookshmam = firstAntaram.children.first;
      expect(firstSookshmam.level, AlpDashaLevel.sookshmam);
      expect(firstSookshmam.children, hasLength(9));

      var cursor = firstSookshmam.startTime;
      for (final pranam in firstSookshmam.children) {
        expect(pranam.startTime, cursor);
        cursor = pranam.endTime;
      }
      expect(cursor, firstSookshmam.endTime);
    });

    test('pranam blocks use fixed duration and end with deham chunks', () async {
      final timeline = dashaEngine.generate(padaWindow: await _samplePadaWindow());
      final firstPranam = timeline
          .root
          .children
          .first
          .children
          .first
          .children
          .first
          .children
          .first;

      expect(firstPranam.level, AlpDashaLevel.pranam);
      expect(firstPranam.children, isNotEmpty);

      var cursor = firstPranam.startTime;
      for (final deham in firstPranam.children) {
        expect(deham.level, AlpDashaLevel.deham);
        expect(deham.startTime, cursor);
        expect(deham.durationMicroseconds, lessThanOrEqualTo(600000000));
        cursor = deham.endTime;
      }
      expect(cursor, firstPranam.endTime);

      final fullDehams =
          firstPranam.children.where((block) => block.durationMicroseconds == 600000000);
      expect(fullDehams.length, greaterThanOrEqualTo(8));
    });

    test('children are contiguous and cover each parent without gaps', () async {
      final timeline = dashaEngine.generate(padaWindow: await _samplePadaWindow());

      void assertCoverage(AlpDashaBlock parent) {
        if (parent.children.isEmpty) {
          return;
        }

        expect(parent.children.first.startTime, parent.startTime);

        for (var i = 0; i < parent.children.length; i++) {
          final child = parent.children[i];
          expect(child.sequence, i);
          if (i > 0) {
            expect(child.startTime, parent.children[i - 1].endTime);
          }
          assertCoverage(child);
        }

        expect(parent.children.last.endTime, parent.endTime);
      }

      assertCoverage(timeline.root);
    });

    test('flat timeline includes every level and deham leaves', () async {
      final timeline = dashaEngine.generate(padaWindow: await _samplePadaWindow());

      expect(timeline.allBlocks.first.level, AlpDashaLevel.pada);
      expect(
        timeline.allBlocks.where((entry) => entry.level == AlpDashaLevel.deham),
        hasLength(timeline.leafBlocks.length),
      );
      expect(timeline.leafBlocks, isNotEmpty);
      expect(timeline.leafBlocks.first.path, isNotEmpty);
    });

    test('rejects zero-span windows', () {
      final invalid = AlpTimeWindow(
        birthDateTime: DateTime(2026, 1, 1),
        eventDateTime: DateTime(2026, 1, 1),
        padaIndex: 0,
        padaIndexInRashi: 0,
        rashiIndex: 0,
        startTime: DateTime(2026, 1, 1),
        endTime: DateTime(2026, 1, 1),
        padaStartLongitude: 0,
        padaEndLongitude: 3,
        rashiStartTime: DateTime(2026, 1, 1),
        rashiEndTime: DateTime(2036, 1, 1),
        rashiStartLongitude: 0,
        rashiEndLongitude: 30,
        traversedArcseconds: 0,
        elapsed: AlpDurationBreakdown.fromTotalSeconds(0),
        remaining: AlpDurationBreakdown.fromTotalSeconds(86400),
        rashiTimeline: const [],
      );

      expect(
        () => dashaEngine.generate(padaWindow: invalid),
        throwsArgumentError,
      );
    });
  });
}
