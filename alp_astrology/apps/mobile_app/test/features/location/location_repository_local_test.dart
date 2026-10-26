import 'package:alp_database/alp_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/features/location/data/datasources/location_local_datasource.dart';
import 'package:alp_mobile_app/features/location/data/mappers/location_mapper.dart';
import 'package:alp_mobile_app/features/location/data/repositories/location_repository_local.dart';
import 'package:alp_mobile_app/features/location/data/services/location_index_cache.dart';
import 'package:alp_mobile_app/features/location/domain/entities/location_place.dart';

class _InMemoryLocationDataSource implements LocationLocalDataSource {
  final List<LocationCollection> _rows = <LocationCollection>[];

  @override
  Future<int> count() async => _rows.length;

  @override
  Future<void> insertAll(List<LocationCollection> locations) async {
    _rows.addAll(locations);
  }

  @override
  Future<void> clearAll() async => _rows.clear();

  @override
  Future<List<String>> getCountries() async {
    return _rows.map((row) => row.country).toSet().toList()..sort();
  }

  @override
  Future<List<String>> getStates(String country) async {
    return _rows
        .where((row) => row.country.toLowerCase() == country.toLowerCase())
        .map((row) => row.state)
        .toSet()
        .toList()
      ..sort();
  }

  @override
  Future<List<LocationCollection>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  }) async {
    final normalized = keyword.trim().toLowerCase();
    final matches = _rows.where((row) {
      if (row.country.toLowerCase() != country.toLowerCase()) {
        return false;
      }
      if (state != null &&
          state.isNotEmpty &&
          row.state.toLowerCase() != state.toLowerCase()) {
        return false;
      }
      return row.citySearch.startsWith(normalized);
    }).toList()
      ..sort((a, b) => a.city.compareTo(b.city));

    return matches.take(limit).toList();
  }

  @override
  Future<List<LocationCollection>> listCitiesInState({
    required String country,
    required String state,
  }) async {
    final matches = _rows
        .where((row) =>
            row.country.toLowerCase() == country.toLowerCase() &&
            row.state.toLowerCase() == state.toLowerCase())
        .toList()
      ..sort((a, b) => a.city.compareTo(b.city));
    return matches;
  }

  @override
  Future<LocationCollection?> getByLocationId(String locationId) async {
    for (final row in _rows) {
      if (row.locationId == locationId) {
        return row;
      }
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocationRepositoryLocal repository;
  late LocationIndexCache indexCache;

  setUp(() async {
    indexCache = LocationIndexCache();
    final dataSource = _InMemoryLocationDataSource();
    repository = LocationRepositoryLocal(
      dataSource: dataSource,
      indexCache: indexCache,
      autoSeed: false,
    );

    await dataSource.insertAll([
      LocationMapper.fromSeedJson({
        'locationId': 'india|tamil nadu|chennai',
        'country': 'India',
        'state': 'Tamil Nadu',
        'city': 'Chennai',
        'latitude': 13.08784,
        'longitude': 80.27847,
        'timezone': 'Asia/Kolkata',
      }),
      LocationMapper.fromSeedJson({
        'locationId': 'india|tamil nadu|thanjavur',
        'country': 'India',
        'state': 'Tamil Nadu',
        'city': 'Thanjavur',
        'latitude': 10.78523,
        'longitude': 79.13909,
        'timezone': 'Asia/Kolkata',
      }),
      LocationMapper.fromSeedJson({
        'locationId': 'india|kerala|kochi',
        'country': 'India',
        'state': 'Kerala',
        'city': 'Kochi',
        'latitude': 9.9689,
        'longitude': 76.2593,
        'timezone': 'Asia/Kolkata',
      }),
    ]);

    indexCache.replace(
      countries: ['India'],
      statesByCountry: {
        'India': ['Kerala', 'Tamil Nadu'],
      },
    );
  });

  test('returns countries from index cache', () async {
    expect(await repository.getCountries(), ['India']);
  });

  test('returns states for country', () async {
    expect(await repository.getStates('India'), ['Kerala', 'Tamil Nadu']);
  });

  test('searches cities by prefix within state', () async {
    final results = await repository.searchCities(
      country: 'India',
      state: 'Tamil Nadu',
      keyword: 'Th',
    );

    expect(results.map((place) => place.city), ['Thanjavur']);
  });

  test('searches cities across country when state omitted', () async {
    final results = await repository.searchCities(
      country: 'India',
      keyword: 'K',
    );

    expect(results.map((place) => place.city), contains('Kochi'));
  });

  test('loads city details by id', () async {
    final place = await repository.getCityDetails('india|tamil nadu|chennai');
    expect(place, isA<LocationPlace>());
    expect(place?.city, 'Chennai');
    expect(place?.timezone, 'Asia/Kolkata');
  });
}
