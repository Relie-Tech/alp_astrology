import '../../horoscope/domain/entities/birth_details.dart';
import '../../location/domain/entities/location_place.dart';
import '../../client_management/domain/entities/client.dart';

/// Input for a Prasannam calculation at [queryMoment].
class PrasannamQuery {
  const PrasannamQuery({
    required this.prashnaNumber,
    required this.place,
    required this.queryMoment,
  });

  /// Prasanna number in 1…120 (each step = 3°).
  final int prashnaNumber;

  /// Query place (lat / lon / timezone).
  final LocationPlace place;

  /// Instant used for current lagna and planet longitudes.
  final DateTime queryMoment;

  /// Degrees added to current lagna: [prashnaNumber] × 3.
  int get offsetDegrees => prashnaNumber * 3;

  @override
  bool operator ==(Object other) {
    return other is PrasannamQuery &&
        other.prashnaNumber == prashnaNumber &&
        other.place.locationId == place.locationId &&
        other.queryMoment.millisecondsSinceEpoch ==
            queryMoment.millisecondsSinceEpoch;
  }

  @override
  int get hashCode => Object.hash(
        prashnaNumber,
        place.locationId,
        queryMoment.millisecondsSinceEpoch,
      );

  /// Synthetic [BirthDetails] so the horoscope pipeline runs at [queryMoment].
  BirthDetails toBirthDetails() {
    final day = DateTime(
      queryMoment.year,
      queryMoment.month,
      queryMoment.day,
    );
    return BirthDetails(
      clientId:
          'prasannam-${prashnaNumber}_${queryMoment.microsecondsSinceEpoch}',
      name: 'PRASHNA',
      gender: ClientGender.other,
      dateOfBirth: day,
      timeOfBirth: queryMoment,
      country: place.country,
      state: place.state,
      city: place.city,
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone,
      dashaReferenceDate: queryMoment,
    );
  }
}
