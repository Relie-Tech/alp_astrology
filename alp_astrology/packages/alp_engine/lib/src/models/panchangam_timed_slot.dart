/// One timed row in Mukkuna Velai / Panchabhoota schedules.
class PanchangamTimedSlot {
  /// Creates [PanchangamTimedSlot].
  const PanchangamTimedSlot({
    required this.serial,
    required this.labelKey,
    required this.start,
    required this.end,
  });

  /// Serial number (1-based).
  final int serial;

  /// Canonical label key for UI localization.
  final String labelKey;

  /// Local start time.
  final DateTime start;

  /// Local end time.
  final DateTime end;
}

/// Mukkuna Velai timetable for one day.
class MukkunaVelaiResult {
  /// Creates [MukkunaVelaiResult].
  const MukkunaVelaiResult({required this.slots});

  final List<PanchangamTimedSlot> slots;
}

/// Panchabhoota Thatuvam timetable for one day.
class PanchabhootaResult {
  /// Creates [PanchabhootaResult].
  const PanchabhootaResult({required this.slots});

  final List<PanchangamTimedSlot> slots;
}
