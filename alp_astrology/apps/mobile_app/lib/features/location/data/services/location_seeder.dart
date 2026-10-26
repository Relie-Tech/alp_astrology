import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:alp_database/alp_database.dart';

import '../../../../shared/assets/alp_assets.dart';
import '../datasources/location_local_datasource.dart';
import '../mappers/location_mapper.dart';
import 'location_index_cache.dart';

/// Bundled offline location dataset importer.
class LocationSeeder {
  /// Creates [LocationSeeder].
  const LocationSeeder(this._dataSource, this._indexCache);

  static const assetPath = 'assets/locations/locations_seed.jsonl';
  static const batchSize = 500;
  static const expectedMinCount = 30000;

  final LocationLocalDataSource _dataSource;
  final LocationIndexCache _indexCache;

  /// Imports seed data when the database is empty or partially seeded.
  Future<void> seedIfNeeded() async {
    // Country/state pickers must work even before city DB is ready.
    if (!_indexCache.isLoaded) {
      final fromDisk = await _indexCache.loadFromDisk();
      if (!fromDisk) {
        await _indexCache.loadFromAsset();
      }
    }

    final count = await _dataSource.count();
    if (count >= expectedMinCount) {
      await ensureAliasLocations();
      return;
    }

    if (count > 0 && count < expectedMinCount) {
      debugPrint(
        'ALP LocationSeeder: Partial seed detected ($count items). '
        'Clearing and re-seeding...',
      );
      await _dataSource.clearAll();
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
    var linesSinceYield = 0;

    for (final line in const LineSplitter().convert(raw)) {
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

    if (!_indexCache.isLoaded) {
      _indexCache.replace(
        countries: countries.toList(),
        statesByCountry: statesByCountry.map(
          (key, value) => MapEntry(key, value.toList()),
        ),
      );
      await _indexCache.saveToDisk();
    }
    await ensureAliasLocations();
    debugPrint(
      'ALP LocationSeeder: Finished seeding ${countries.length} countries',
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
