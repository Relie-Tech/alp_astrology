import '../models/alp_arp_result.dart';
import '../models/alp_calibration.dart';
import '../utils/angle_utils.dart';
import '../utils/nakshatra_resolver.dart';
import '../vimshottari/vimshottari_timeline_builder.dart';

/// Computes ARP — Moon anchor synchronized with active Vimshottari dasha progression.
///
/// ARP represents the exact nakshatra and degree position where the active
/// Vimshottari dasha wheel operates across the 27 sidereal nakshatras.
class AlpArpEngine {
  /// Creates [AlpArpEngine].
  const AlpArpEngine({
    this.calibration = AlpProgressionCalibration.legacy,
  });

  /// Vikalai calibration shared with ALP progression.
  final AlpProgressionCalibration calibration;

  /// Resolves ARP at [eventLocalDateTime].
  AlpArpResult calculate({
    required double birthMoonLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    final birthUtc = birthDateTime.toUtc();
    final eventUtc = eventLocalDateTime.toUtc();

    if (eventUtc.isBefore(birthUtc)) {
      return AlpArpResult(
        birthMoonLongitude: birthMoonLongitude,
        progressionLongitude: 0,
        arpLongitude: AngleUtils.normalizeLongitude(birthMoonLongitude),
      );
    }

    final timeline = VimshottariTimelineBuilder.build(
      moonLongitude: birthMoonLongitude,
      birthDate: birthUtc,
    );

    const nakshatraSpan = VimshottariTimelineBuilder.nakshatraSpanDegrees;
    final birthNakshatra = NakshatraResolver.resolve(birthMoonLongitude);
    final birthNakshatraIndex = birthNakshatra.index;
    final birthOffsetInNakshatra =
        AngleUtils.normalizeLongitude(birthMoonLongitude) -
            (birthNakshatraIndex * nakshatraSpan);

    double resolvedArpLongitude = birthMoonLongitude;

    for (var k = 0; k < timeline.mahadashas.length; k++) {
      final period = timeline.mahadashas[k];
      final isLast = k == timeline.mahadashas.length - 1;

      if (period.contains(eventUtc) || (isLast && !eventUtc.isBefore(period.endAt))) {
        final totalMillis =
            period.endAt.difference(period.startAt).inMilliseconds;
        final elapsedMillis =
            eventUtc.difference(period.startAt).inMilliseconds;
        final fraction = totalMillis > 0
            ? (elapsedMillis / totalMillis).clamp(0.0, 1.0)
            : 0.0;

        final nakshatraIndex = (birthNakshatraIndex + k) % 27;
        final nakshatraStart = nakshatraIndex * nakshatraSpan;

        if (k == 0) {
          final remainingArcInNakshatra = nakshatraSpan - birthOffsetInNakshatra;
          resolvedArpLongitude = AngleUtils.normalizeLongitude(
            birthMoonLongitude + (fraction * remainingArcInNakshatra),
          );
        } else {
          resolvedArpLongitude = AngleUtils.normalizeLongitude(
            nakshatraStart + (fraction * nakshatraSpan),
          );
        }
        break;
      }
    }

    final progression = AngleUtils.forwardArcDegrees(
      fromLongitude: birthMoonLongitude,
      toLongitude: resolvedArpLongitude,
    );

    return AlpArpResult(
      birthMoonLongitude: birthMoonLongitude,
      progressionLongitude: progression,
      arpLongitude: resolvedArpLongitude,
    );
  }
}
