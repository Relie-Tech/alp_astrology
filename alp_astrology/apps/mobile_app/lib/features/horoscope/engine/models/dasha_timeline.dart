import 'mahadasha.dart';

/// Ordered Vimshottari mahadasha timeline from birth.
class DashaTimeline {
  /// Creates [DashaTimeline].
  const DashaTimeline({
    required this.mahadashas,
  });

  /// Mahadasha periods in chronological order.
  final List<Mahadasha> mahadashas;

  /// Resolves the mahadasha active on [date].
  Mahadasha? mahadashaAt(DateTime date) {
    for (final period in mahadashas) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }

  /// Text lines for each mahadasha period.
  List<String> timelineLines({
    required String Function(DateTime date) formatDate,
  }) {
    return mahadashas
        .map(
          (period) =>
              '${period.lord}: ${formatDate(period.startAt)} – ${formatDate(period.endAt)}',
        )
        .toList(growable: false);
  }
}
