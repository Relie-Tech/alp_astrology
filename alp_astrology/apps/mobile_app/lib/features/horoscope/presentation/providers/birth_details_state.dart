import '../../../client_management/domain/entities/client.dart';

/// Form state for the birth details screen.
class BirthDetailsState {
  /// Creates [BirthDetailsState].
  const BirthDetailsState({
    this.client,
    this.dateOfBirth,
    this.timeOfBirth,
    this.country = '',
    this.state = '',
    this.city = '',
    this.latitude = '',
    this.longitude = '',
    this.timezone = '',
    this.fieldErrors = const {},
  });

  /// Selected client for this form.
  final Client? client;

  /// Date of birth.
  final DateTime? dateOfBirth;

  /// Time of birth.
  final DateTime? timeOfBirth;

  /// Country name.
  final String country;

  /// State or region name.
  final String state;

  /// City name.
  final String city;

  /// Latitude text input.
  final String latitude;

  /// Longitude text input.
  final String longitude;

  /// Timezone text input.
  final String timezone;

  /// Validation errors keyed by field name.
  final Map<String, String> fieldErrors;

  /// Whether the form has any validation errors.
  bool get hasErrors => fieldErrors.isNotEmpty;

  /// Creates a copy with optional overrides.
  BirthDetailsState copyWith({
    Client? client,
    DateTime? dateOfBirth,
    DateTime? timeOfBirth,
    String? country,
    String? state,
    String? city,
    String? latitude,
    String? longitude,
    String? timezone,
    Map<String, String>? fieldErrors,
    bool clearDateOfBirth = false,
    bool clearTimeOfBirth = false,
  }) {
    return BirthDetailsState(
      client: client ?? this.client,
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      timeOfBirth: clearTimeOfBirth ? null : (timeOfBirth ?? this.timeOfBirth),
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezone: timezone ?? this.timezone,
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }
}
