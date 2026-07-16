import 'pratyantardasha.dart';

/// A single Vimshottari antardasha period within a mahadasha.
class Antardasha {
  /// Creates [Antardasha].
  const Antardasha({
    required this.lord,
    required this.mahadashaLord,
    required this.sequence,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
    this.pratyantardashas = const <Pratyantardasha>[],
  });

  /// Antardasha lord.
  final String lord;

  /// Parent mahadasha lord.
  final String mahadashaLord;

  /// Position within the mahadasha (1–9).
  final int sequence;

  /// Period start timestamp.
  final DateTime startAt;

  /// Period end timestamp.
  final DateTime endAt;

  /// Duration of this antardasha in years.
  final double durationYears;

  /// Nine pratyantardashas within this antardasha.
  final List<Pratyantardasha> pratyantardashas;

  /// Whether [date] falls within this antardasha.
  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }

  /// Resolves the pratyantardasha active on [date].
  Pratyantardasha? pratyantardashaAt(DateTime date) {
    for (final period in pratyantardashas) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }

  /// Combined label `{mahadashaLord}/{lord}`.
  String get pathLabel => '$mahadashaLord/$lord';
}
