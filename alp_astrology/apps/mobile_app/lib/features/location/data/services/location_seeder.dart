import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:alp_database/alp_database.dart';

import '../../../../shared/assets/alp_assets.dart';
import '../../domain/entities/location_place.dart';
import '../datasources/location_local_datasource.dart';
import '../mappers/location_mapper.dart';
import 'custom_location_storage.dart';
import 'location_index_cache.dart';

/// Bundled offline location dataset importer.
class LocationSeeder {
  /// Creates [LocationSeeder].
  const LocationSeeder(this._dataSource, this._indexCache);

  static const assetPath = 'assets/locations/locations_seed.jsonl';
  static const batchSize = 500;
  static const expectedMinCount = 30000;

  /// Fast in-memory cache of parsed places for zero-latency fallback searches.
  static List<LocationPlace>? inMemoryPlaces;

  /// Adds a custom place to in-memory cache so it is immediately searchable.
  static void addInMemoryPlace(LocationPlace place) {
    if (inMemoryPlaces == null) {
      inMemoryPlaces = [place];
    } else {
      inMemoryPlaces!.removeWhere((p) => p.locationId == place.locationId);
      inMemoryPlaces!.insert(0, place);
    }
  }

  final LocationLocalDataSource _dataSource;
  final LocationIndexCache _indexCache;

  /// Imports seed data when the database is empty or partially seeded.
  Future<void> seedIfNeeded() async {
    // Country/state pickers must work even before city DB is ready.
    if (!_indexCache.isLoaded) {
      try {
        final fromDisk = await _indexCache.loadFromDisk();
        if (!fromDisk) {
          await _indexCache.loadFromAsset();
        }
      } catch (e) {
        debugPrint('ALP LocationSeeder: Index pre-load warning: $e');
      }
    }

    try {
      final count = await _dataSource.count();
      if (count >= expectedMinCount) {
        await ensureAliasLocations();
    await ensureCustomLocations();
        return;
      }

      if (count > 0 && count < expectedMinCount) {
        debugPrint(
          'ALP LocationSeeder: Partial seed detected ($count items). '
          'Clearing and re-seeding...',
        );
        await _dataSource.clearAll();
      }
    } catch (e) {
      debugPrint('ALP LocationSeeder: Database inspection error: $e');
    }

    final raw = await AlpAssets.loadString(assetPath);
    if (raw.trim().isEmpty) {
      debugPrint('ALP LocationSeeder: FATAL ERROR - seed file empty');
      return;
    }
    debugPrint(
      'ALP LocationSeeder: Successfully loaded ${raw.length} bytes of seed data',
    );

    final countries = <String>{};
    final statesByCountry = <String, Set<String>>{};
    final batch = <LocationCollection>[];
    final memPlaces = <LocationPlace>[];
    var linesSinceYield = 0;

    for (final line in const LineSplitter().convert(raw)) {
      if (line.trim().isEmpty) {
        continue;
      }

      final json = jsonDecode(line) as Map<String, dynamic>;
      final collection = LocationMapper.fromSeedJson(json);
      batch.add(collection);
      memPlaces.add(LocationMapper.toDomain(collection));

      countries.add(collection.country);
      statesByCountry
          .putIfAbsent(collection.country, () => <String>{})
          .add(collection.state);

      if (batch.length >= batchSize) {
        inMemoryPlaces = memPlaces;
        try {
          await _dataSource.insertAll(batch);
        } catch (e) {
          debugPrint('ALP LocationSeeder: Batch insert error (non-fatal): $e');
        }
        batch.clear();
        // Yield so the UI can paint (critical on first iOS launch, prevents thread freezing on Web).
        if (kIsWeb) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        } else {
          await Future<void>.delayed(Duration.zero);
        }
      }

      linesSinceYield++;
      if (linesSinceYield >= 2000) {
        linesSinceYield = 0;
        if (kIsWeb) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        } else {
          await Future<void>.delayed(Duration.zero);
        }
      }
    }

    if (batch.isNotEmpty) {
      try {
        await _dataSource.insertAll(batch);
      } catch (e) {
        debugPrint('ALP LocationSeeder: Final batch insert error (non-fatal): $e');
      }
    }

    inMemoryPlaces = memPlaces;

    if (!_indexCache.isLoaded) {
      _indexCache.replace(
        countries: countries.toList(),
        statesByCountry: statesByCountry.map(
          (key, value) => MapEntry(key, value.toList()),
        ),
      );
      try {
        await _indexCache.saveToDisk();
      } catch (e) {
        debugPrint('ALP LocationSeeder: Index cache save error: $e');
      }
    }
    await ensureAliasLocations();
    await ensureCustomLocations();
    debugPrint(
      'ALP LocationSeeder: Finished seeding ${countries.length} countries, '
      '${memPlaces.length} locations active',
    );
  }

  /// Adds common alternate spellings missing from older seed imports.
  Future<void> ensureAliasLocations() async {
    const aliasRows = <Map<String, dynamic>>[
      {
        'locationId': 'india|puducherry|pondicherry',
        'country': 'India',
        'state': 'Puducherry',
        'city': 'Pondicherry',
        'latitude': 11.93381,
        'longitude': 79.82979,
        'timezone': 'Asia/Kolkata',
      },
    ];

    try {
      final batch = <LocationCollection>[];
      for (final json in aliasRows) {
        final id = json['locationId'] as String;
        final existing = await _dataSource.getByLocationId(id);
        if (existing == null) {
          batch.add(LocationMapper.fromSeedJson(json));
        }
      }

      if (batch.isNotEmpty) {
        await _dataSource.insertAll(batch);
      }
    } catch (e) {
      debugPrint('ALP LocationSeeder: ensureAliasLocations warning (non-fatal): $e');
    }
  }

  /// Restores user-defined custom locations from preferences into cache & database.
  Future<void> ensureCustomLocations() async {
    try {
      final customPlaces = await CustomLocationStorage.load();
      if (customPlaces.isEmpty) {
        return;
      }
      for (final place in customPlaces) {
        addInMemoryPlace(place);
        final existing = await _dataSource.getByLocationId(place.locationId);
        if (existing == null) {
          await _dataSource.insertLocation(LocationMapper.toCollection(place));
        }
      }
    } catch (e) {
      debugPrint('ALP LocationSeeder: ensureCustomLocations warning: $e');
    }
  }
}
