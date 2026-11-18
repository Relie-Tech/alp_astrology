import 'package:flutter/foundation.dart';
import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';

import '../../domain/location_search_utils.dart';
import 'location_local_datasource.dart';

/// Isar-backed location datasource.
class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  /// Creates [LocationLocalDataSourceImpl].
  const LocationLocalDataSourceImpl(this._database);

  final IsarDatabase _database;

  Future<Isar> _isar() => _database.open();

  @override
  Future<int> count() async {
    try {
      final isar = await _isar();
      return isar.locationCollections.count();
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] count error: $e');
      return 0;
    }
  }

  @override
  Future<void> insertAll(List<LocationCollection> locations) async {
    if (locations.isEmpty) {
      return;
    }

    try {
      final isar = await _isar();
      await isar.writeTxn(() async {
        await isar.locationCollections.putAll(locations);
      });
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] insertAll error: $e');
      rethrow;
    }
  }

  @override
  Future<void> insertLocation(LocationCollection location) async {
    try {
      final isar = await _isar();
      await isar.writeTxn(() async {
        await isar.locationCollections.put(location);
      });
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] insertLocation error: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final isar = await _isar();
      await isar.writeTxn(() async {
        await isar.locationCollections.clear();
      });
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] clearAll error: $e');
    }
  }

  @override
  Future<List<String>> getCountries() async {
    try {
      final isar = await _isar();
      final rows = await isar.locationCollections.where().findAll();
      final countries = rows.map((row) => row.country).toSet().toList()
        ..sort();
      return countries;
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] getCountries error: $e');
      return const [];
    }
  }

  @override
  Future<List<String>> getStates(String country) async {
    try {
      final isar = await _isar();
      final rows = await isar.locationCollections
          .filter()
          .countryEqualTo(country, caseSensitive: false)
          .findAll();
      final states = rows.map((row) => row.state).toSet().toList()..sort();
      return states;
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] getStates error: $e');
      return const [];
    }
  }

  @override
  Future<List<LocationCollection>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  }) async {
    final keywords = LocationSearchUtils.expandKeywords(keyword);
    if (keywords.isEmpty) {
      return const [];
    }

    final seen = <String>{};
    final results = <LocationCollection>[];

    try {
      final isar = await _isar();
      final hasCountry = country.trim().isNotEmpty;
      final hasState = state != null && state.trim().isNotEmpty;
      final stateFilters =
          hasState ? LocationSearchUtils.expandStateFilter(state) : const <String>[];

      Future<void> collect(String searchKey, String? stateFilter) async {
        final rows = await (hasCountry
                ? (stateFilter != null && stateFilter.trim().isNotEmpty
                    ? isar.locationCollections
                        .filter()
                        .countryEqualTo(country, caseSensitive: false)
                        .stateEqualTo(stateFilter, caseSensitive: false)
                        .citySearchStartsWith(searchKey, caseSensitive: false)
                    : isar.locationCollections
                        .filter()
                        .countryEqualTo(country, caseSensitive: false)
                        .citySearchStartsWith(searchKey, caseSensitive: false))
                : isar.locationCollections
                    .filter()
                    .citySearchStartsWith(searchKey, caseSensitive: false))
            .sortByCity()
            .limit(limit)
            .findAll();

        for (final row in rows) {
          if (seen.add(row.locationId)) {
            results.add(row);
          }
        }
      }

      if (hasState && stateFilters.isNotEmpty) {
        for (final stateFilter in stateFilters) {
          for (final searchKey in keywords) {
            await collect(searchKey, stateFilter);
            if (results.length >= limit) {
              break;
            }
          }
          if (results.length >= limit) {
            break;
          }
        }
      } else {
        for (final searchKey in keywords) {
          await collect(searchKey, null);
          if (results.length >= limit) {
            break;
          }
        }
      }

      results.sort((a, b) => a.city.compareTo(b.city));
      if (results.length > limit) {
        return results.sublist(0, limit);
      }
    } catch (e, stack) {
      debugPrint('[LocationLocalDataSourceImpl] searchCities error: $e\n$stack');
    }

    return results;
  }

  @override
  Future<List<LocationCollection>> listCitiesInState({
    required String country,
    required String state,
  }) async {
    final stateFilters = LocationSearchUtils.expandStateFilter(state);
    if (stateFilters.isEmpty) {
      return const [];
    }

    final seen = <String>{};
    final results = <LocationCollection>[];

    try {
      final isar = await _isar();
      for (final stateFilter in stateFilters) {
        final rows = await isar.locationCollections
            .filter()
            .countryEqualTo(country, caseSensitive: false)
            .stateEqualTo(stateFilter, caseSensitive: false)
            .sortByCity()
            .findAll();

        for (final row in rows) {
          if (seen.add(row.locationId)) {
            results.add(row);
          }
        }
      }

      results.sort((a, b) => a.city.compareTo(b.city));
    } catch (e, stack) {
      debugPrint('[LocationLocalDataSourceImpl] listCitiesInState error: $e\n$stack');
    }

    return results;
  }

  @override
  Future<LocationCollection?> getByLocationId(String locationId) async {
    try {
      final isar = await _isar();
      return isar.locationCollections
          .filter()
          .locationIdEqualTo(locationId)
          .findFirst();
    } catch (e) {
      debugPrint('[LocationLocalDataSourceImpl] getByLocationId error: $e');
      return null;
    }
  }
}
