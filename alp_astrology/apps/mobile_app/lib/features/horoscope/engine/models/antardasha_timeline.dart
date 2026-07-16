import 'antardasha.dart';
import 'mahadasha_with_antardashas.dart';
import 'pratyantardasha.dart';
import 'pranadasha.dart';
import 'sookshmadasha.dart';

/// Full mahadasha timeline with nested sub-periods.
class AntardashaTimeline {
  /// Creates [AntardashaTimeline].
  const AntardashaTimeline({
    required this.periods,
  });

  /// Mahadasha periods each with nested sub-periods.
  final List<MahadashaWithAntardashas> periods;

  /// Resolves the antardasha active on [date].
  Antardasha? antardashaAt(DateTime date) {
    for (final period in periods) {
      final antardasha = period.antardashaAt(date);
      if (antardasha != null) {
        return antardasha;
      }
    }
    return null;
  }

  /// Resolves the pratyantardasha active on [date].
  Pratyantardasha? pratyantardashaAt(DateTime date) {
    for (final period in periods) {
      for (final antardasha in period.antardashas) {
        final pratyantardasha = antardasha.pratyantardashaAt(date);
        if (pratyantardasha != null) {
          return pratyantardasha;
        }
      }
    }
    return null;
  }

  /// Resolves the sookshma dasha active on [date].
  Sookshmadasha? sookshmadashaAt(DateTime date) {
    for (final pratyantardasha in allPratyantardashas) {
      final sookshmadasha = pratyantardasha.sookshmadashaAt(date);
      if (sookshmadasha != null) {
        return sookshmadasha;
      }
    }
    return null;
  }

  /// Resolves the prana dasha active on [date].
  Pranadasha? pranadashaAt(DateTime date) {
    for (final sookshmadasha in allSookshmadashas) {
      final pranadasha = sookshmadasha.pranadashaAt(date);
      if (pranadasha != null) {
        return pranadasha;
      }
    }
    return null;
  }

  /// Flat list of all antardashas in chronological order.
  List<Antardasha> get allAntardashas {
    return periods
        .expand((period) => period.antardashas)
        .toList(growable: false);
  }

  /// Flat list of all pratyantardashas in chronological order.
  List<Pratyantardasha> get allPratyantardashas {
    return allAntardashas
        .expand((period) => period.pratyantardashas)
        .toList(growable: false);
  }

  /// Flat list of all sookshma periods in chronological order.
  List<Sookshmadasha> get allSookshmadashas {
    return allPratyantardashas
        .expand((period) => period.sookshmadashas)
        .toList(growable: false);
  }

  /// Flat list of all prana periods in chronological order.
  List<Pranadasha> get allPranadashas {
    return allSookshmadashas
        .expand((period) => period.pranadashas)
        .toList(growable: false);
  }

  /// Serializes dasha rows for validation tooling.
  List<Map<String, Object?>> toValidationRows() {
    final rows = <Map<String, Object?>>[];

    for (final antardasha in allAntardashas) {
      rows.add(_row(
        level: 'antardasha',
        path: antardasha.pathLabel,
        lord: antardasha.lord,
        sequence: antardasha.sequence,
        startAt: antardasha.startAt,
        endAt: antardasha.endAt,
        durationYears: antardasha.durationYears,
        mahadashaLord: antardasha.mahadashaLord,
      ));

      for (final pratyantardasha in antardasha.pratyantardashas) {
        rows.add(_row(
          level: 'pratyantardasha',
          path: pratyantardasha.pathLabel,
          lord: pratyantardasha.lord,
          sequence: pratyantardasha.sequence,
          startAt: pratyantardasha.startAt,
          endAt: pratyantardasha.endAt,
          durationYears: pratyantardasha.durationYears,
          mahadashaLord: pratyantardasha.mahadashaLord,
          antardashaLord: pratyantardasha.antardashaLord,
        ));

        for (final sookshmadasha in pratyantardasha.sookshmadashas) {
          rows.add(_row(
            level: 'sookshmadasha',
            path: sookshmadasha.pathLabel,
            lord: sookshmadasha.lord,
            sequence: sookshmadasha.sequence,
            startAt: sookshmadasha.startAt,
            endAt: sookshmadasha.endAt,
            durationYears: sookshmadasha.durationYears,
            mahadashaLord: sookshmadasha.mahadashaLord,
            antardashaLord: sookshmadasha.antardashaLord,
            pratyantardashaLord: sookshmadasha.pratyantardashaLord,
          ));

          for (final pranadasha in sookshmadasha.pranadashas) {
            rows.add(_row(
              level: 'pranadasha',
              path: pranadasha.pathLabel,
              lord: pranadasha.lord,
              sequence: pranadasha.sequence,
              startAt: pranadasha.startAt,
              endAt: pranadasha.endAt,
              durationYears: pranadasha.durationYears,
              mahadashaLord: pranadasha.mahadashaLord,
              antardashaLord: pranadasha.antardashaLord,
              pratyantardashaLord: pranadasha.pratyantardashaLord,
              sookshmaLord: pranadasha.sookshmaLord,
            ));
          }
        }
      }
    }

    return rows;
  }

  static Map<String, Object?> _row({
    required String level,
    required String path,
    required String lord,
    required int sequence,
    required DateTime startAt,
    required DateTime endAt,
    required double durationYears,
    required String mahadashaLord,
    String? antardashaLord,
    String? pratyantardashaLord,
    String? sookshmaLord,
  }) {
    return <String, Object?>{
      'level': level,
      'mahadashaLord': mahadashaLord,
      if (antardashaLord != null) 'antardashaLord': antardashaLord,
      if (pratyantardashaLord != null) 'pratyantardashaLord': pratyantardashaLord,
      if (sookshmaLord != null) 'sookshmaLord': sookshmaLord,
      'lord': lord,
      'sequence': sequence,
      'path': path,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt.toIso8601String(),
      'durationYears': durationYears,
    };
  }
}
