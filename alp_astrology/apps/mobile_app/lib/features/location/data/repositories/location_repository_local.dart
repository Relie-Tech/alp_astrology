import '../../domain/entities/location_place.dart';
import '../../domain/location_repository.dart';
import '../../domain/location_search_utils.dart';
import '../datasources/location_local_datasource.dart';
import '../mappers/location_mapper.dart';
import '../services/location_index_cache.dart';
import '../services/location_seeder.dart';

/// Offline [LocationRepository] backed by Isar.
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
    return (await _dataSource.count()) > 0;
  }

  @override
  Future<void> ensureSeeded() {
    if (!autoSeed) {
      return Future.value();
    }
    return _seedReady ??= _seeder.seedIfNeeded();
  }

  /// Country/state dropdowns — uses bundled index, does not wait for city seed.
  Future<void> ensureIndexReady() {
    return _indexReady ??= _loadIndex();
  }

  Future<void> _loadIndex() async {
    if (_indexCache.isLoaded) {
      return;
    }
    if (await _indexCache.loadFromDisk()) {
      return;
    }
    if (await _indexCache.loadFromAsset()) {
      // Persist for next cold start without re-reading the asset.
      await _indexCache.saveToDisk();
      return;
    }
    await ensureSeeded();
    if (_indexCache.isLoaded) {
      return;
    }
    final countries = await _dataSource.getCountries();
    if (countries.isEmpty) {
      throw StateError(
        'Location index could not be loaded from asset or database.',
      );
    }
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

  @override
  Future<List<String>> getCountries() async {
    await ensureIndexReady();
    return _indexCache.countries;
  }

  @override
  Future<List<String>> getStates(String country) async {
    await ensureIndexReady();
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
    await ensureSeeded();

    final rows = await _dataSource.listCitiesInState(
      country: country,
      state: LocationSearchUtils.canonicalStateName(state),
    );
    return rows.map(LocationMapper.toDomain).toList();
  }

  @override
  Future<List<LocationPlace>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  }) async {
    await ensureSeeded();

    final rows = await _dataSource.searchCities(
      country: country,
      state: state,
      keyword: keyword,
      limit: limit,
    );
    return rows.map(LocationMapper.toDomain).toList();
  }

  @override
  Future<LocationPlace?> getCityDetails(String locationId) async {
    await ensureSeeded();
    final row = await _dataSource.getByLocationId(locationId);
    if (row == null) {
      return null;
    }
    return LocationMapper.toDomain(row);
  }
}
