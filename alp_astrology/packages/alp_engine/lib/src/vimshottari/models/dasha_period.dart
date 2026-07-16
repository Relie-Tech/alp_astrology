/// A Vimshottari dasha period with calendar boundaries.
class DashaPeriod {
  const DashaPeriod({
    required this.lord,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
    required this.sequence,
    this.children = const <DashaPeriod>[],
  });

  final String lord;
  final DateTime startAt;
  final DateTime endAt;
  final double durationYears;
  final int sequence;
  final List<DashaPeriod> children;

  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }
}

/// Mahadasha timeline from birth moon nakshatra.
class VimshottariTimeline {
  const VimshottariTimeline({required this.mahadashas});

  final List<DashaPeriod> mahadashas;

  DashaPeriod? periodAt(DateTime date, {List<DashaPeriod>? periods}) {
    final list = periods ?? mahadashas;
    for (final period in list) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }
}
