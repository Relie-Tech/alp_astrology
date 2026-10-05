import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// In-memory country/state index for fast dropdowns.
class LocationIndexCache {
  List<String> _countries = const [];
  Map<String, List<String>> _statesByCountry = const {};
  bool _loaded = false;

  /// Whether index data is available in memory.
  bool get isLoaded => _loaded && _countries.isNotEmpty;

  /// Sorted country names.
  List<String> get countries => List<String>.unmodifiable(_countries);

  /// States for [country].
  List<String> statesFor(String country) {
    return List<String>.unmodifiable(
      _statesByCountry[country] ?? const [],
    );
  }

  /// Replaces index data after seeding.
  void replace({
    required List<String> countries,
    required Map<String, List<String>> statesByCountry,
  }) {
    _countries = List<String>.from(countries)..sort();
    _statesByCountry = statesByCountry.map(
      (key, value) => MapEntry(key, List<String>.from(value)..sort()),
    );
    _loaded = true;
  }

  /// Loads index from app documents, if present.
  Future<bool> loadFromDisk() async {
    if (kIsWeb) return false;
    final file = await _indexFile();
    if (!await file.exists()) {
      return false;
    }

    final decoded = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final countries = (decoded['countries'] as List<dynamic>)
        .map((entry) => entry as String)
        .toList();
    final statesRaw = decoded['statesByCountry'] as Map<String, dynamic>;
    final statesByCountry = statesRaw.map(
      (key, value) => MapEntry(
        key,
        (value as List<dynamic>).map((entry) => entry as String).toList(),
      ),
    );

    replace(countries: countries, statesByCountry: statesByCountry);
    return true;
  }

  /// Persists index to app documents.
  Future<void> saveToDisk() async {
    if (kIsWeb) return;
    final file = await _indexFile();
    final payload = <String, dynamic>{
      'countries': _countries,
      'statesByCountry': _statesByCountry,
    };
    await file.writeAsString(jsonEncode(payload));
  }

  Future<File> _indexFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/location_index_v1.json');
  }
}
