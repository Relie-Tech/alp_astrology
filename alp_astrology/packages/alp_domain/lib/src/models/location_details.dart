/// Geographic details used for horoscope inputs.
class LocationDetails {
  /// Creates an immutable [LocationDetails].
  const LocationDetails({
    required this.placeName,
    required this.latitude,
    required this.longitude,
    this.timeZone,
    this.country,
    this.state,
  });

  /// Human-readable place name.
  final String placeName;

  /// Latitude in decimal degrees.
  final double latitude;

  /// Longitude in decimal degrees.
  final double longitude;

  /// Optional IANA timezone id (for example, `Asia/Kolkata`).
  final String? timeZone;

  /// Optional country name.
  final String? country;

  /// Optional state/region name.
  final String? state;
}

