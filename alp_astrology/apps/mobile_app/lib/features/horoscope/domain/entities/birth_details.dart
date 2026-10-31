import 'package:flutter/foundation.dart';

import '../../../client_management/domain/entities/client.dart';

/// Birth input collected for horoscope calculation.
@immutable
class BirthDetails {
  /// Creates [BirthDetails].
  const BirthDetails({
    required this.clientId,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    required this.timeOfBirth,
    required this.country,
    required this.state,
    required this.city,
    this.latitude,
    this.longitude,
    required this.timezone,
    this.dashaReferenceDate,
  });

  /// Linked client identifier.
  final String clientId;

  /// Client name.
  final String name;

  /// Client gender.
  final ClientGender gender;

  /// Date of birth.
  final DateTime dateOfBirth;

  /// Time of birth.
  final DateTime timeOfBirth;

  /// Birth country.
  final String country;

  /// Birth state or region.
  final String state;

  /// Birth city.
  final String city;

  /// Optional latitude.
  final double? latitude;

  /// Optional longitude.
  final double? longitude;

  /// IANA or display timezone.
  final String timezone;

  /// When set, Vimshottari dasha resolves against this instant instead of now.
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

  /// Stable hash for cache keys.
  int get calculationHash => Object.hash(
        clientId,
        dateOfBirth.year,
        dateOfBirth.month,
        dateOfBirth.day,
        timeOfBirth.hour,
        timeOfBirth.minute,
        timeOfBirth.second,
        latitude,
        longitude,
        timezone,
        dashaReferenceDate,
      );

  @override
  bool operator ==(Object other) {
    return other is BirthDetails &&
        other.clientId == clientId &&
        other.name == name &&
        other.gender == gender &&
        other.dateOfBirth == dateOfBirth &&
        other.timeOfBirth.hour == timeOfBirth.hour &&
        other.timeOfBirth.minute == timeOfBirth.minute &&
        other.timeOfBirth.second == timeOfBirth.second &&
        other.country == country &&
        other.state == state &&
        other.city == city &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.timezone == timezone &&
        other.dashaReferenceDate == dashaReferenceDate;
  }

  @override
  int get hashCode => calculationHash;

  /// Keeps birth data intact and sets dasha reference to [moment].
  BirthDetails withDashaReferenceMoment(DateTime moment) {
    return BirthDetails(
      clientId: clientId,
      name: name,
      gender: gender,
      dateOfBirth: dateOfBirth,
      timeOfBirth: timeOfBirth,
      country: country,
      state: state,
      city: city,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      dashaReferenceDate: moment,
    );
  }

  /// Time-correction: same birth date/place, new clock time (H:M:S).
  BirthDetails withBirthTime(DateTime time) {
    final corrected = DateTime(
      dateOfBirth.year,
      dateOfBirth.month,
      dateOfBirth.day,
      time.hour,
      time.minute,
      time.second,
    );
    return BirthDetails(
      clientId: clientId,
      name: name,
      gender: gender,
      dateOfBirth: dateOfBirth,
      timeOfBirth: corrected,
      country: country,
      state: state,
      city: city,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      dashaReferenceDate: dashaReferenceDate,
    );
  }

  /// Date-correction: same birth time/place, new calendar date (Y-M-D).
  BirthDetails withBirthDate(DateTime date) {
    final correctedDate = DateTime(date.year, date.month, date.day);
    final correctedTime = DateTime(
      date.year,
      date.month,
      date.day,
      timeOfBirth.hour,
      timeOfBirth.minute,
      timeOfBirth.second,
    );
    return BirthDetails(
      clientId: clientId,
      name: name,
      gender: gender,
      dateOfBirth: correctedDate,
      timeOfBirth: correctedTime,
      country: country,
      state: state,
      city: city,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      dashaReferenceDate: dashaReferenceDate,
    );
  }

  /// Canonical demo chart (Thiruvarur reference chart) for free trial exploration.
  static BirthDetails demoThiruvarur() {
    return BirthDetails(
      clientId: 'alp_demo_thiruvarur',
      name: 'மாதிரி ஜாதகம் (Demo Chart)',
      gender: ClientGender.male,
      dateOfBirth: DateTime(1985, 5, 15),
      timeOfBirth: DateTime(1985, 5, 15, 5, 45, 0),
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Thiruvarur',
      latitude: 10.77,
      longitude: 79.63,
      timezone: 'Asia/Kolkata',
    );
  }
}
