/// One hora period with ruling graha and local start/end times.
class HoraSlot {
  /// Creates [HoraSlot].
  const HoraSlot({
    required this.number,
    required this.lord,
    required this.start,
    required this.end,
    required this.isDay,
  });

  /// Slot index within its section (1–12).
  final int number;

  /// Ruling graha name (English canonical).
  final String lord;

  /// Local start time.
  final DateTime start;

  /// Local end time.
  final DateTime end;

  /// Whether this slot belongs to the daytime section.
  final bool isDay;
}
