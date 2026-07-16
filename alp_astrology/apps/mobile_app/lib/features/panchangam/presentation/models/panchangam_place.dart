import 'package:flutter/foundation.dart';

import '../mappers/panchangam_transit_mapper.dart';

/// Geographic reference for Panchangam sunrise and ephemeris calculations.
@immutable
class PanchangamPlace {
  const PanchangamPlace({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.label,
  });

  final double latitude;
  final double longitude;
  final String timezone;
  final String? label;

  /// Default Chennai reference used by the Panchangam hub screen.
  static const PanchangamPlace defaultPlace = PanchangamPlace(
    latitude: PanchangamTransitMapper.defaultLatitude,
    longitude: PanchangamTransitMapper.defaultLongitude,
    timezone: PanchangamTransitMapper.defaultTimezone,
    label: PanchangamTransitMapper.defaultCity,
  );

  @override
  bool operator ==(Object other) {
    return other is PanchangamPlace &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.timezone == timezone &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude, timezone, label);
}
