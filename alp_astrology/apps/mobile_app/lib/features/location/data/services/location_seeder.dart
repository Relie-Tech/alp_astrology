import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'package:alp_database/alp_database.dart';

import '../datasources/location_local_datasource.dart';
import '../mappers/location_mapper.dart';
import 'location_index_cache.dart';

/// Bundled offline location dataset importer.
class LocationSeeder {
  /// Creates [LocationSeeder].
  const LocationSeeder(this._dataSource, this._indexCache);

  static const assetPath = 'assets/locations/locations_seed.jsonl';
  static const batchSize = 1000;

  final LocationLocalDataSource _dataSource;
  final LocationIndexCache _indexCache;

  /// Imports seed data when the database is empty or partially seeded.
  Future<void> seedIfNeeded() async {
    final count = await _dataSource.count();
    if (count >= 30000) {
      if (!_indexCache.isLoaded) {
        await _indexCache.loadFromDisk();
      }
      await ensureAliasLocations();
      return;
    }

    if (count > 0 && count < 30000) {
      debugPrint('ALP LocationSeeder: Partial seed detected ($count items). Clearing and re-seeding...');
      await _dataSource.clearAll();
    }

    String? raw;
    final candidates = <String>[
      assetPath,
      'packages/alp_mobile_app/$assetPath',
      'alp_astrology/apps/mobile_app/$assetPath',
    ];
    for (final path in candidates) {
      try {
        final content = await rootBundle.loadString(path);
        if (content.trim().isNotEmpty) {
          raw = content;
          break;
        }
      } catch (_) {}
    }

    if (raw == null || raw.isEmpty) {
      debugPrint('ALP LocationSeeder: FATAL ERROR - Could not load seed file on Web!');
      return;
    }
    debugPrint('ALP LocationSeeder: Successfully loaded ${raw.length} bytes of seed data');
    final countries = <String>{};
    final statesByCountry = <String, Set<String>>{};
    final batch = <LocationCollection>[];

    for (final line in raw.split('\n')) {
      if (line.trim().isEmpty) {
        continue;
      }

      final json = jsonDecode(line) as Map<String, dynamic>;
      final collection = LocationMapper.fromSeedJson(json);
      batch.add(collection);

      countries.add(collection.country);
      statesByCountry
          .putIfAbsent(collection.country, () => <String>{})
          .add(collection.state);

      if (batch.length >= batchSize) {
        await _dataSource.insertAll(batch);
        batch.clear();
      }
    }

    if (batch.isNotEmpty) {
      await _dataSource.insertAll(batch);
    }

    _indexCache.replace(
      countries: countries.toList(),
      statesByCountry: statesByCountry.map(
        (key, value) => MapEntry(key, value.toList()),
      ),
    );
    await _indexCache.saveToDisk();
    await ensureAliasLocations();
    debugPrint('ALP LocationSeeder: Finished seeding ${countries.length} countries');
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
  }
}
