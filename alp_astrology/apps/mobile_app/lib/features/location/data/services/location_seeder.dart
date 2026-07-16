import 'dart:convert';

import 'package:flutter/services.dart';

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

  /// Imports seed data when the database is empty.
  Future<void> seedIfNeeded() async {
    if (await _dataSource.count() > 0) {
      if (!_indexCache.isLoaded) {
        await _indexCache.loadFromDisk();
      }
      await ensureAliasLocations();
      return;
    }

    final raw = await rootBundle.loadString(assetPath);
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
