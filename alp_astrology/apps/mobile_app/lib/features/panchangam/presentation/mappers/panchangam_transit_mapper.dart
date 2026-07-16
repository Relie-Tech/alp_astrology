import '../../../client_management/domain/entities/client.dart';
import '../../../horoscope/domain/entities/birth_details.dart';
import '../models/panchangam_place.dart';

/// Builds horoscope input for Panchangam daily transit (gochara) charts.
abstract final class PanchangamTransitMapper {
  /// Default reference place until a Panchangam location picker is wired.
  static const String defaultCity = 'Chennai';
  static const String defaultState = 'Tamil Nadu';
  static const String defaultCountry = 'India';
  static const String defaultTimezone = 'Asia/Kolkata';
  static const double defaultLatitude = 13.08784;
  static const double defaultLongitude = 80.27847;

  /// Morning reference time for the selected calendar day (local).
  static const int referenceHour = 6;
  static const int referenceMinute = 0;

  /// Panchangam transit charts use this synthetic client id.
  static const String transitClientId = 'panchangam-transit';

  /// Converts [date] (date-only) into [BirthDetails] for engine calculation.
  static BirthDetails birthDetailsForDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final referenceMoment = DateTime(
      day.year,
      day.month,
      day.day,
      referenceHour,
      referenceMinute,
    );

    return BirthDetails(
      clientId: transitClientId,
      name: 'Panchangam',
      gender: ClientGender.other,
      dateOfBirth: day,
      timeOfBirth: referenceMoment,
      country: defaultCountry,
      state: defaultState,
      city: defaultCity,
      latitude: defaultLatitude,
      longitude: defaultLongitude,
      timezone: defaultTimezone,
      dashaReferenceDate: referenceMoment,
    );
  }

  /// Birth place for client-specific Panchangam (e.g. horoscope result tab).
  static PanchangamPlace placeFromBirthDetails(BirthDetails details) {
    final parts = <String>[
      details.city.trim(),
      details.state.trim(),
      details.country.trim(),
    ].where((part) => part.isNotEmpty);

    return PanchangamPlace(
      latitude: details.latitude ?? defaultLatitude,
      longitude: details.longitude ?? defaultLongitude,
      timezone: details.timezone.trim().isEmpty ? defaultTimezone : details.timezone,
      label: parts.join(', '),
    );
  }
}
