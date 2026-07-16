import 'dasha_segment.dart';
import 'rasi_segment.dart';

/// Resolved Actively Running Planet indicator for a chart moment.
class ActiveArpSnapshot {
  const ActiveArpSnapshot({
    required this.dashaName,
    required this.rasiName,
    required this.rasiIndex,
    required this.elapsedInDashaYears,
    required this.dashaStartAt,
    required this.dashaEndAt,
    required this.dashaSegment,
    required this.rasiSegment,
  });

  /// Active Vimshottari mahadasha lord (e.g. Jupiter).
  final String dashaName;

  /// Rasi cell where the ARP indicator should render.
  final String rasiName;

  /// Zero-based index inside [dashaSegment.rasiSegments].
  final int rasiIndex;

  /// Years elapsed inside the current mahadasha.
  final double elapsedInDashaYears;

  final DateTime dashaStartAt;
  final DateTime dashaEndAt;
  final DashaSegment dashaSegment;
  final RasiSegment rasiSegment;
}
