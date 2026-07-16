/// Geographic place for offline birth-location selection.
class LocationPlace {
  /// Creates [LocationPlace].
  const LocationPlace({
    required this.locationId,
    required this.country,
    required this.state,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  /// Stable id (`country|state|city` lowercase).
  final String locationId;

  /// Country display name.
  final String country;

  /// State / province display name.
  final String state;

  /// City / town display name.
  final String city;

  /// Decimal latitude.
  final double latitude;

  /// Decimal longitude.
  final double longitude;

  /// IANA timezone id.
  final String timezone;
}
