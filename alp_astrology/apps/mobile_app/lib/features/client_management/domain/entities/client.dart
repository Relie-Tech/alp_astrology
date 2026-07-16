/// Client gender options for client management UI.
enum ClientGender {
  /// Male.
  male('Male'),

  /// Female.
  female('Female'),

  /// Other.
  other('Other');

  const ClientGender(this.label);

  /// Display label.
  final String label;
}

/// Client profile with birth details for local persistence.
class Client {
  /// Creates [Client].
  const Client({
    required this.id,
    required this.name,
    required this.gender,
    this.dateOfBirth,
    this.timeOfBirth,
    this.country = '',
    this.state = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.timezone = '',
  });

  /// Unique client identifier.
  final String id;

  /// Client display name.
  final String name;

  /// Client gender.
  final ClientGender gender;

  /// Date of birth.
  final DateTime? dateOfBirth;

  /// Time of birth.
  final DateTime? timeOfBirth;

  /// Birth country.
  final String country;

  /// Birth state or region.
  final String state;

  /// Birth city.
  final String city;

  /// Birth latitude.
  final double? latitude;

  /// Birth longitude.
  final double? longitude;

  /// IANA timezone.
  final String timezone;

  /// Whether enough birth details exist for horoscope calculation.
  bool get hasCompleteBirthProfile {
    return dateOfBirth != null &&
        timeOfBirth != null &&
        country.trim().isNotEmpty &&
        city.trim().isNotEmpty;
  }

  /// Short subtitle for the client list.
  String get listSubtitle {
    if (hasCompleteBirthProfile && dateOfBirth != null) {
      final cityLabel = city.trim();
      if (cityLabel.isNotEmpty) {
        return '$cityLabel • ${_formatDate(dateOfBirth!)}';
      }
      return _formatDate(dateOfBirth!);
    }
    return gender.label;
  }

  /// Creates a copy with optional overrides.
  Client copyWith({
    String? id,
    String? name,
    ClientGender? gender,
    DateTime? dateOfBirth,
    DateTime? timeOfBirth,
    String? country,
    String? state,
    String? city,
    double? latitude,
    double? longitude,
    String? timezone,
    bool clearDateOfBirth = false,
    bool clearTimeOfBirth = false,
    bool clearLatitude = false,
    bool clearLongitude = false,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      timeOfBirth: clearTimeOfBirth ? null : (timeOfBirth ?? this.timeOfBirth),
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      latitude: clearLatitude ? null : (latitude ?? this.latitude),
      longitude: clearLongitude ? null : (longitude ?? this.longitude),
      timezone: timezone ?? this.timezone,
    );
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
