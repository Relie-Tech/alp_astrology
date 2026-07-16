/// A single Vimshottari prana dasha period within a sookshma dasha.
class Pranadasha {
  /// Creates [Pranadasha].
  const Pranadasha({
    required this.lord,
    required this.sookshmaLord,
    required this.pratyantardashaLord,
    required this.antardashaLord,
    required this.mahadashaLord,
    required this.sequence,
    required this.startAt,
    required this.endAt,
    required this.durationYears,
  });

  /// Prana dasha lord.
  final String lord;

  /// Parent sookshma dasha lord.
  final String sookshmaLord;

  /// Parent pratyantardasha lord.
  final String pratyantardashaLord;

  /// Parent antardasha lord.
  final String antardashaLord;

  /// Parent mahadasha lord.
  final String mahadashaLord;

  /// Position within the sookshma period (1–9).
  final int sequence;

  /// Period start timestamp.
  final DateTime startAt;

  /// Period end timestamp.
  final DateTime endAt;

  /// Duration of this prana period in years.
  final double durationYears;

  /// Whether [date] falls within this prana period.
  bool contains(DateTime date) {
    return !date.isBefore(startAt) && date.isBefore(endAt);
  }

  /// Combined label for all five dasha lords.
  String get pathLabel =>
      '$mahadashaLord/$antardashaLord/$pratyantardashaLord/$sookshmaLord/$lord';
}
