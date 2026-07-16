import 'package:alp_database/alp_database.dart';

import '../../domain/entities/location_place.dart';
import '../../domain/location_search_utils.dart';

/// Maps between [LocationCollection] and [LocationPlace].
abstract final class LocationMapper {
  static LocationPlace toDomain(LocationCollection collection) {
    return LocationPlace(
      locationId: collection.locationId,
      country: collection.country,
      state: collection.state,
      city: collection.city,
      latitude: collection.latitude,
      longitude: collection.longitude,
      timezone: collection.timezone,
    );
  }

  static LocationCollection toCollection(LocationPlace place) {
    return LocationCollection()
      ..locationId = place.locationId
      ..country = place.country
      ..state = place.state
      ..city = place.city
      ..citySearch = LocationSearchUtils.normalizeToken(place.city).isEmpty
          ? place.city.toLowerCase()
          : LocationSearchUtils.normalizeToken(place.city)
      ..latitude = place.latitude
      ..longitude = place.longitude
      ..timezone = place.timezone;
  }

  static LocationCollection fromSeedJson(Map<String, dynamic> json) {
    final country = json['country'] as String;
    final state = json['state'] as String;
    final city = json['city'] as String;

    return LocationCollection()
      ..locationId = json['locationId'] as String
      ..country = country
      ..state = state
      ..city = city
      ..citySearch = LocationSearchUtils.normalizeToken(city).isEmpty
          ? city.toLowerCase()
          : LocationSearchUtils.normalizeToken(city)
      ..latitude = (json['latitude'] as num).toDouble()
      ..longitude = (json['longitude'] as num).toDouble()
      ..timezone = json['timezone'] as String;
  }
}
