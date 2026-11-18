import 'package:alp_database/alp_database.dart';

/// Local persistence for offline location records.
abstract class LocationLocalDataSource {
  /// Total stored location rows.
  Future<int> count();

  /// Bulk insert location rows.
  Future<void> insertAll(List<LocationCollection> locations);

  /// Inserts or updates a single location record.
  Future<void> insertLocation(LocationCollection location);

  /// Clears all location rows.
  Future<void> clearAll();

  /// Distinct countries.
  Future<List<String>> getCountries();

  /// Distinct states for [country].
  Future<List<String>> getStates(String country);

  /// All cities in a state, sorted alphabetically.
  Future<List<LocationCollection>> listCitiesInState({
    required String country,
    required String state,
  });

  /// Prefix city search.
  Future<List<LocationCollection>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  });

  /// Lookup by stable id.
  Future<LocationCollection?> getByLocationId(String locationId);
}
