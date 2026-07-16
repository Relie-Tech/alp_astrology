import '../vimshottari/models/dasha_period.dart';
import '../vimshottari/vimshottari_rules.dart';
import '../vimshottari/vimshottari_timeline_builder.dart';
import 'dasha_rasi_registry.dart';
import 'models/active_arp_snapshot.dart';

/// Resolves the Actively Running Planet (ARP) rasi from birth → event time.
///
/// Dasha timing comes from Vimshottari (Moon nakshatra balance). Rasi placement
/// inside the active mahadasha comes from [DashaRasiRegistry] — never from
/// hardcoded switch/cases in this class.
class DashaManager {
  const DashaManager({
    required this.registry,
  });

  final DashaRasiRegistry registry;

  /// Computes the active ARP cell for [eventDateTime].
  ActiveArpSnapshot resolve({
    required double moonLongitude,
    required DateTime birthDateTime,
    required DateTime eventDateTime,
  }) {
    final birth = birthDateTime.toUtc();
    final event = eventDateTime.toUtc();
    if (event.isBefore(birth)) {
      throw ArgumentError.value(
        eventDateTime,
        'eventDateTime',
        'Event cannot be before birth.',
      );
    }

    final timeline = VimshottariTimelineBuilder.build(
      moonLongitude: moonLongitude,
      birthDate: birth,
    );

    final mahadasha = _mahadashaAt(timeline, event);
    if (mahadasha == null) {
      throw StateError(
        'No mahadasha covers $event — extend timeline or check birth data.',
      );
    }

    final dashaSegment = registry.segmentFor(mahadasha.lord);
    final elapsedYears = _yearsBetween(mahadasha.startAt, event);
    final rasiIndex = dashaSegment.rasiIndexAt(elapsedYears);
    final rasiSegment = dashaSegment.rasiSegments[rasiIndex];

    return ActiveArpSnapshot(
      dashaName: mahadasha.lord,
      rasiName: rasiSegment.rasiName,
      rasiIndex: rasiIndex,
      elapsedInDashaYears: elapsedYears,
      dashaStartAt: mahadasha.startAt,
      dashaEndAt: mahadasha.endAt,
      dashaSegment: dashaSegment,
      rasiSegment: rasiSegment,
    );
  }

  DashaPeriod? _mahadashaAt(VimshottariTimeline timeline, DateTime event) {
    return timeline.periodAt(event);
  }

  static double _yearsBetween(DateTime start, DateTime end) {
    final micros = end.toUtc().difference(start.toUtc()).inMicroseconds;
    final microsPerYear =
        VimshottariRules.daysPerYear * Duration.microsecondsPerDay;
    return micros / microsPerYear;
  }
}
