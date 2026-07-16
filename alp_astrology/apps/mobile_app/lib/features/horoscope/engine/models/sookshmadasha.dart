import 'pranadasha.dart';

/// A single Vimshottari sookshma dasha period within a pratyantardasha.
class Sookshmadasha {
  /// Creates [Sookshmadasha].
  const Sookshmadasha({
    required this.lord,
    required this.pratyantardashaLord,
    required this.antardashaLord,
    required this.mahadashaLord,
    required this.sequence,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
    this.pranadashas = const <Pranadasha>[],
  });
  /// Sookshma dasha lord.
  final String lord;

  /// Parent pratyantardasha lord.
  final String pratyantardashaLord;

  /// Parent antardasha lord.
  final String antardashaLord;

  /// Parent mahadasha lord.
  final String mahadashaLord;

  /// Position within the pratyantardasha (1–9).
  final int sequence;

  /// Period start timestamp.
  final DateTime startAt;

  /// Period end timestamp.
  final DateTime endAt;

  /// Duration of this sookshma period in years.
  final double durationYears;

  /// Nine prana periods within this sookshma dasha.
  final List<Pranadasha> pranadashas;

  /// Whether [date] falls within this sookshma period.
  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }

  /// Resolves the prana period active on [date].
  Pranadasha? pranadashaAt(DateTime date) {
    for (final period in pranadashas) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }

  /// Combined label `{mahadashaLord}/{antardashaLord}/{pratyantardashaLord}/{lord}`.
  String get pathLabel =>
      '$mahadashaLord/$antardashaLord/$pratyantardashaLord/$lord';
}