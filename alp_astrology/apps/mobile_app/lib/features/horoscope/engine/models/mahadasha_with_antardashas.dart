import 'antardasha.dart';
import 'mahadasha.dart';

/// A mahadasha with its nested antardasha periods.
class MahadashaWithAntardashas {
  /// Creates [MahadashaWithAntardashas].
  const MahadashaWithAntardashas({
    required this.mahadasha,
    required this.antardashas,
    required this.occurrence,
  });

  /// Parent mahadasha period.
  final Mahadasha mahadasha;

  /// Nine antardashas within [mahadasha].
  final List<Antardasha> antardashas;

  /// Occurrence index of this mahadasha lord in the full timeline (1-based).
  final int occurrence;

  /// Resolves the antardasha active on [date].
  Antardasha? antardashaAt(DateTime date) {
    for (final period in antardashas) {
      if (period.contains(date)) {
        return period;
      }
    }
    return null;
  }
}
