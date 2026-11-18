import 'entities/location_place.dart';

/// Offline birth-place lookup contract.
abstract class LocationRepository {
  /// Whether the local location database has been seeded.
  Future<bool> isSeeded();

  /// Imports bundled seed data when the database is empty.
  Future<void> ensureSeeded();

  /// Distinct countries sorted alphabetically.
  Future<List<String>> getCountries();

  /// States / provinces for [country].
  Future<List<String>> getStates(String country);

  /// Prefix search for cities within [country] and optional [state].
  Future<List<LocationPlace>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  });

  /// All cities/towns within [country] and [state].
  Future<List<LocationPlace>> listCitiesInState({
    required String country,
    required String state,
  });

  /// Loads a city by stable [locationId].
  Future<LocationPlace?> getCityDetails(String locationId);

  /// Adds a custom user-defined location to local storage & cache.
  Future<void> addCustomLocation(LocationPlace place);

  /// Lists all custom places added by the user.
  Future<List<LocationPlace>> getCustomLocations();
}
