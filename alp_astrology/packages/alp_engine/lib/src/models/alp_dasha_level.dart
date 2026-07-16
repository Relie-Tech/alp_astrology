/// Discrete ALP nested dasha hierarchy level (1 = Pada … 6 = Deham).
enum AlpDashaLevel {
  /// Level 1 — Pada / Dasha (405 days).
  pada(1, 'Pada'),

  /// Level 2 — Bhukti (45 days).
  bhukti(2, 'Bhukti'),

  /// Level 3 — Antaram (5 days).
  antaram(3, 'Antaram'),

  /// Level 4 — Sookshmam (13 h 20 m).
  sookshmam(4, 'Sookshmam'),

  /// Level 5 — Pranam (1 h 28 m 53.333 s).
  pranam(5, 'Pranam'),

  /// Level 6 — Deham (10-minute structural chunks).
  deham(6, 'Deham');

  const AlpDashaLevel(this.depth, this.label);

  /// One-based depth in the hierarchy.
  final int depth;

  /// English label for UI and logging.
  final String label;

  /// Next subdivision level, or `null` at [deham].
  AlpDashaLevel? get childLevel {
    if (this == AlpDashaLevel.deham) {
      return null;
    }
    return AlpDashaLevel.values[depth];
  }

  /// Parent level, or `null` at [pada].
  AlpDashaLevel? get parentLevel {
    if (this == AlpDashaLevel.pada) {
      return null;
    }
    return AlpDashaLevel.values[depth - 2];
  }
}

/// Fixed block duration for each ALP dasha level.
abstract final class AlpDashaDurations {
  /// Level 1 — exactly 405 days.
  static const Duration pada = Duration(days: 405);

  /// Level 2 — exactly 45 days.
  static const Duration bhukti = Duration(days: 45);

  /// Level 3 — exactly 5 days.
  static const Duration antaram = Duration(days: 5);

  /// Level 4 — 13 hours 20 minutes (800 minutes).
  static const Duration sookshmam = Duration(minutes: 800);

  /// Level 5 — 1 h 28 m 53.333 s (= 16,000/3 seconds).
  static const Duration pranam = Duration(
    seconds: 5333,
    microseconds: 333333,
  );

  /// Level 6 — exactly 10 minutes.
  static const Duration deham = Duration(minutes: 10);

  /// Block duration for [level].
  static Duration forLevel(AlpDashaLevel level) {
    return switch (level) {
      AlpDashaLevel.pada => pada,
      AlpDashaLevel.bhukti => bhukti,
      AlpDashaLevel.antaram => antaram,
      AlpDashaLevel.sookshmam => sookshmam,
      AlpDashaLevel.pranam => pranam,
      AlpDashaLevel.deham => deham,
    };
  }

  /// Expected full-width child count when parent is an exact multiple.
  static const int childrenPerParent = 9;

  static void assertInvariants() {
    assert(pada.inSeconds == bhukti.inSeconds * childrenPerParent);
    assert(bhukti.inSeconds == antaram.inSeconds * childrenPerParent);
    assert(antaram.inSeconds == sookshmam.inSeconds * childrenPerParent);
    assert(sookshmam.inMinutes == 800);
    assert(deham.inMinutes == 10);
    assert(pranam.inSeconds == 5333);
    assert(pranam.inMicroseconds % 1000000 == 333333);
  }
}
