/// Neutral calculation input passed to an [AstrologyEngine].
class EngineCalculationRequest {
  /// Creates [EngineCalculationRequest].
  const EngineCalculationRequest({
    required this.clientId,
    required this.clientName,
    required this.dateOfBirth,
    required this.timeOfBirth,
    required this.birthPlace,
    required this.country,
    required this.state,
    required this.city,
    this.latitude,
    this.longitude,
    this.timezone = '',
    this.dashaReferenceDate,
  });

  /// Linked client identifier.
  final String clientId;

  /// Client display name.
  final String clientName;

  /// Date of birth.
  final DateTime dateOfBirth;

  /// Time of birth.
  final DateTime timeOfBirth;

  /// Formatted birth place.
  final String birthPlace;

  /// Country name.
  final String country;

  /// State or region.
  final String state;

  /// City name.
  final String city;

  /// Optional latitude.
  final double? latitude;

  /// Optional longitude.
  final double? longitude;

  /// Optional timezone.
  final String timezone;

  /// Optional dasha reference instant (defaults to now in dasha calculator).
  final DateTime? dashaReferenceDate;

  /// Combined date and time of birth.
  DateTime get dateTimeOfBirth => DateTime(
        dateOfBirth.year,
        dateOfBirth.month,
        dateOfBirth.day,
        timeOfBirth.hour,
        timeOfBirth.minute,
        timeOfBirth.second,
      );
}
