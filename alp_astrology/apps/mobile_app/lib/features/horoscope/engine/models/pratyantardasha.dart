import 'sookshmadasha.dart';

/// A single Vimshottari pratyantardasha period within an antardasha.
class Pratyantardasha {
  /// Creates [Pratyantardasha].
  const Pratyantardasha({
    required this.lord,
    required this.antardashaLord,
    required this.mahadashaLord,
    required this.sequence,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
    this.sookshmadashas = const <Sookshmadasha>[],
  });

  /// Pratyantardasha lord.
  final String lord;

  /// Parent antardasha lord.
  final String antardashaLord;

  /// Parent mahadasha lord.
  final String mahadashaLord;

  /// Position within the antardasha (1–9).
  final int sequence;

  /// Period start timestamp.
  final DateTime startAt;

  /// Period end timestamp.
  final DateTime endAt;

  /// Duration of this pratyantardasha in years.
  final double durationYears;

  /// Nine sookshma periods within this pratyantardasha.
  final List<Sookshmadasha> sookshmadashas;

  /// Whether [date] falls within this pratyantardasha.
  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }

  /// Resolves the sookshma period active on [date].
  Sookshmadasha? sookshmadashaAt(DateTime date) {
    for (final period in sookshmadashas) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }

  /// Combined label `{mahadashaLord}/{antardashaLord}/{lord}`.
  String get pathLabel => '$mahadashaLord/$antardashaLord/$lord';
}
