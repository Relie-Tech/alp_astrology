import 'location_details.dart';

/// Birth input details for astrology calculations.
class BirthDetails {
  /// Creates an immutable [BirthDetails].
  const BirthDetails({
    required this.dateTime,
    required this.location,
  });

  /// Birth date and time.
  final DateTime dateTime;

  /// Birth location details.
  final LocationDetails location;
}

