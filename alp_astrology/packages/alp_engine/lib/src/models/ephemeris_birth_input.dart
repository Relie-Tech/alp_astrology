/// Birth details required for Swiss Ephemeris planetary calculations.
class EphemerisBirthInput {
  /// Creates birth input for ephemeris calculations.
  const EphemerisBirthInput({
    required this.dateOfBirth,
    required this.timeOfBirthHour,
    required this.timeOfBirthMinute,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.timeOfBirthSecond = 0,
    this.timezoneOffsetHours,
  });

  /// Local date of birth (time components are ignored).
  final DateTime dateOfBirth;

  /// Local hour of birth (0–23).
  final int timeOfBirthHour;

  /// Local minute of birth (0–59).
  final int timeOfBirthMinute;

  /// Local second of birth (0–59).
  final int timeOfBirthSecond;

  /// Birth latitude in decimal degrees.
  final double latitude;

  /// Birth longitude in decimal degrees.
  final double longitude;

  /// IANA timezone label (for example, `Asia/Kolkata`).
  final String timezone;

  /// UTC offset in hours. When omitted, resolved from [timezone].
  final double? timezoneOffsetHours;

  /// Resolved UTC offset used for Julian day conversion.
  double get resolvedTimezoneOffsetHours =>
      timezoneOffsetHours ?? resolveTimezoneOffsetHours(timezone);

  /// Resolves a UTC offset in hours from a timezone label.
  static double resolveTimezoneOffsetHours(String timezone) {
    final normalized = timezone.trim();
    final lower = normalized.toLowerCase();

    const knownOffsets = <String, double>{
      'asia/kolkata': 5.5,
      'ist': 5.5,
      'india standard time': 5.5,
      'utc': 0,
      'gmt': 0,
    };

    final known = knownOffsets[lower];
    if (known != null) {
      return known;
    }

    final utcPrefix = RegExp(r'^utc([+-])(\d{1,2})(?::?(\d{2}))?$', caseSensitive: false);
    final utcMatch = utcPrefix.firstMatch(normalized);
    if (utcMatch != null) {
      final sign = utcMatch.group(1) == '-' ? -1 : 1;
      final hours = int.parse(utcMatch.group(2)!);
      final minutes = int.parse(utcMatch.group(3) ?? '0');
      return sign * (hours + minutes / 60.0);
    }

    final offsetPrefix = RegExp(r'^([+-])(\d{1,2}):(\d{2})$');
    final offsetMatch = offsetPrefix.firstMatch(normalized);
    if (offsetMatch != null) {
      final sign = offsetMatch.group(1) == '-' ? -1 : 1;
      final hours = int.parse(offsetMatch.group(2)!);
      final minutes = int.parse(offsetMatch.group(3)!);
      return sign * (hours + minutes / 60.0);
    }

    throw ArgumentError.value(
      timezone,
      'timezone',
      'Unsupported timezone. Provide a known label or explicit timezoneOffsetHours.',
    );
  }
}
