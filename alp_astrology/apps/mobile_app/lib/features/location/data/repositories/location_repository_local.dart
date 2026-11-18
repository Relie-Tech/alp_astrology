import 'package:flutter/foundation.dart';

import '../../domain/entities/location_place.dart';
import '../../domain/location_repository.dart';
import '../../domain/location_search_utils.dart';
import '../datasources/location_local_datasource.dart';
import '../mappers/location_mapper.dart';
import '../services/custom_location_storage.dart';
import '../services/location_index_cache.dart';
import '../services/location_seeder.dart';

/// Offline [LocationRepository] backed by Isar with in-memory resilient fallback.
class LocationRepositoryLocal implements LocationRepository {
  /// Creates [LocationRepositoryLocal].
  LocationRepositoryLocal({
    required LocationLocalDataSource dataSource,
    required LocationIndexCache indexCache,
    LocationSeeder? seeder,
    this.autoSeed = true,
  })  : _dataSource = dataSource,
        _indexCache = indexCache,
        _seeder = seeder ?? LocationSeeder(dataSource, indexCache);

  final LocationLocalDataSource _dataSource;
  final LocationIndexCache _indexCache;
  final LocationSeeder _seeder;
  final bool autoSeed;
  Future<void>? _indexReady;
  Future<void>? _seedReady;

  @override
  Future<bool> isSeeded() async {
    try {
      return (await _dataSource.count()) > 0;
    } catch (_) {
      return (LocationSeeder.inMemoryPlaces?.length ?? 0) > 0;
    }
  }

  @override
  Future<void> ensureSeeded() async {
    if (!autoSeed) {
      return;
    }
    if (_seedReady != null) {
      return _seedReady!;
    }
    try {
      _seedReady = _seeder.seedIfNeeded();
      await _seedReady;
    } catch (e) {
      _seedReady = null; // Reset so retry is possible
      rethrow;
    }
  }

  /// Country/state dropdowns — uses bundled index, does not wait for city seed.
  Future<void> ensureIndexReady() async {
    if (_indexReady != null) {
      return _indexReady!;
    }
    try {
      _indexReady = _loadIndex();
      await _indexReady;
    } catch (e) {
      _indexReady = null; // Reset so retry is possible
      rethrow;
    }
  }

  Future<void> _loadIndex() async {
    if (_indexCache.isLoaded) {
      return;
    }
    try {
      if (await _indexCache.loadFromDisk()) {
        return;
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] loadFromDisk warning: $e');
    }
    try {
      if (await _indexCache.loadFromAsset()) {
        await _indexCache.saveToDisk();
        return;
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] loadFromAsset warning: $e');
    }
    try {
      await ensureSeeded();
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] ensureSeeded fallback warning: $e');
    }
    if (_indexCache.isLoaded) {
      return;
    }
    try {
      final countries = await _dataSource.getCountries();
      if (countries.isNotEmpty) {
        final statesByCountry = <String, List<String>>{};
        for (final country in countries) {
          statesByCountry[country] = await _dataSource.getStates(country);
        }
        _indexCache.replace(
          countries: countries,
          statesByCountry: statesByCountry,
        );
        await _indexCache.saveToDisk();
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] fallback index extraction error: $e');
    }
  }

  @override
  Future<List<String>> getCountries() async {
    try {
      await ensureIndexReady();
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] getCountries warning: $e');
    }
    return _indexCache.countries;
  }

  @override
  Future<List<String>> getStates(String country) async {
    try {
      await ensureIndexReady();
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] getStates warning: $e');
    }
    final states = List<String>.from(_indexCache.statesFor(country));
    for (var index = 0; index < states.length; index++) {
      states[index] = LocationSearchUtils.displayStateName(states[index]);
    }
    final uniqueStates = states.toSet().toList()..sort();
    return uniqueStates;
  }

  @override
  Future<List<LocationPlace>> listCitiesInState({
    required String country,
    required String state,
  }) async {
    try {
      await ensureSeeded();
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] ensureSeeded warning: $e');
    }

    try {
      final rows = await _dataSource.listCitiesInState(
        country: country,
        state: LocationSearchUtils.canonicalStateName(state),
      );
      if (rows.isNotEmpty) {
        return rows.map(LocationMapper.toDomain).toList();
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] dataSource listCitiesInState error: $e');
    }

    final mem = LocationSeeder.inMemoryPlaces;
    if (mem != null && mem.isNotEmpty) {
      final canonicalState = LocationSearchUtils.canonicalStateName(state).toLowerCase();
      final targetCountry = country.toLowerCase();
      final matching = mem.where((p) {
        return p.country.toLowerCase() == targetCountry &&
            p.state.toLowerCase() == canonicalState;
      }).toList();
      matching.sort((a, b) => a.city.compareTo(b.city));
      return matching;
    }

    return const [];
  }

  @override
  Future<List<LocationPlace>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  }) async {
    try {
      await ensureSeeded();
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] ensureSeeded warning in searchCities: $e');
    }

    try {
      final customPlaces = await CustomLocationStorage.load();
      final keywords = LocationSearchUtils.expandKeywords(keyword);
      final hasCountry = country.trim().isNotEmpty;
      final hasState = state != null && state.trim().isNotEmpty;
      final matchingCustom = customPlaces.where((p) {
        if (hasCountry && p.country.toLowerCase() != country.toLowerCase()) return false;
        if (hasState && p.state.toLowerCase() != state!.toLowerCase()) return false;
        final norm = LocationSearchUtils.normalizeToken(p.city);
        return keywords.any((k) => norm.startsWith(k));
      }).toList();

      final rows = await _dataSource.searchCities(
        country: country,
        state: state,
        keyword: keyword,
        limit: limit,
      );

      final combined = <LocationPlace>[...matchingCustom];
      final seenIds = matchingCustom.map((p) => p.locationId).toSet();
      for (final r in rows) {
        if (seenIds.add(r.locationId)) {
          combined.add(LocationMapper.toDomain(r));
        }
      }

      if (combined.isNotEmpty) {
        return combined.take(limit).toList();
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] dataSource searchCities error: $e');
    }

    // In-memory fallback if datasource returned empty or threw
    final mem = LocationSeeder.inMemoryPlaces;
    if (mem != null && mem.isNotEmpty) {
      final keywords = LocationSearchUtils.expandKeywords(keyword);
      final hasCountry = country.trim().isNotEmpty;
      final hasState = state != null && state.trim().isNotEmpty;
      final matching = mem.where((p) {
        if (hasCountry && p.country.toLowerCase() != country.toLowerCase()) return false;
        if (hasState && p.state.toLowerCase() != state!.toLowerCase()) return false;
        final norm = LocationSearchUtils.normalizeToken(p.city);
        return keywords.any((k) => norm.startsWith(k));
      }).take(limit).toList();
      matching.sort((a, b) => a.city.compareTo(b.city));
      return matching;
    }

    return const [];
  }

  @override
  Future<LocationPlace?> getCityDetails(String locationId) async {
    try {
      await ensureSeeded();
      final row = await _dataSource.getByLocationId(locationId);
      if (row != null) {
        return LocationMapper.toDomain(row);
      }
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] getCityDetails error: $e');
    }

    final mem = LocationSeeder.inMemoryPlaces;
    if (mem != null) {
      for (final p in mem) {
        if (p.locationId == locationId) {
          return p;
        }
      }
    }
    return null;
  }

  @override
  Future<void> addCustomLocation(LocationPlace place) async {
    await CustomLocationStorage.save(place);
    LocationSeeder.addInMemoryPlace(place);
    try {
      final collection = LocationMapper.toCollection(place);
      await _dataSource.insertLocation(collection);
    } catch (e) {
      debugPrint('[LocationRepositoryLocal] addCustomLocation error: $e');
    }
  }

  @override
  Future<List<LocationPlace>> getCustomLocations() async {
    return CustomLocationStorage.load();
  }
}
