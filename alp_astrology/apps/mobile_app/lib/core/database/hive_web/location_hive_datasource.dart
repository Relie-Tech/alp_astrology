import 'dart:convert';
import 'package:alp_database/alp_database.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/location/data/datasources/location_local_datasource.dart';
import '../../../features/location/domain/location_search_utils.dart';

class LocationHiveDataSourceImpl implements LocationLocalDataSource {
  static const String _boxName = 'locations_web_box';
  Box<String>? _box;

  Future<Box<String>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<String>(_boxName);
    return _box!;
  }

  @override
  Future<int> count() async {
    final box = await _getBox();
    return box.length;
  }

  @override
  Future<void> insertAll(List<LocationCollection> locations) async {
    final box = await _getBox();
    final Map<String, String> entries = {};
    for (final loc in locations) {
      final map = {
        'locationId': loc.locationId,
        'country': loc.country,
        'state': loc.state,
        'city': loc.city,
        'citySearch': loc.citySearch,
        'latitude': loc.latitude,
        'longitude': loc.longitude,
        'timezone': loc.timezone,
      };
      entries[loc.locationId] = jsonEncode(map);
    }
    await box.putAll(entries);
  }

  @override
  Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  @override
  Future<LocationCollection?> getByLocationId(String locationId) async {
    final box = await _getBox();
    final jsonStr = box.get(locationId);
    if (jsonStr == null) return null;
    return _fromJson(jsonStr);
  }

  @override
  Future<List<String>> getCountries() async {
    final box = await _getBox();
    final Set<String> countries = {};
    for (final key in box.keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        final loc = _fromJson(jsonStr);
        countries.add(loc.country);
      }
    }
    return countries.toList()..sort();
  }

  @override
  Future<List<String>> getStates(String country) async {
    final box = await _getBox();
    final Set<String> states = {};
    for (final key in box.keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        final loc = _fromJson(jsonStr);
        if (loc.country.toLowerCase() == country.toLowerCase()) {
          states.add(loc.state);
        }
      }
    }
    return states.toList()..sort();
  }

  @override
  Future<List<LocationCollection>> listCitiesInState({
    required String country,
    required String state,
  }) async {
    final box = await _getBox();
    final List<LocationCollection> results = [];
    for (final key in box.keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        final loc = _fromJson(jsonStr);
        if (loc.country.toLowerCase() == country.toLowerCase() &&
            loc.state.toLowerCase() == state.toLowerCase()) {
          results.add(loc);
        }
      }
    }
    results.sort((a, b) => a.city.compareTo(b.city));
    return results;
  }

  @override
  Future<List<LocationCollection>> searchCities({
    required String country,
    String? state,
    required String keyword,
    int limit = 50,
  }) async {
    final box = await _getBox();
    final List<LocationCollection> results = [];
    final lowerQuery = keyword.toLowerCase().trim();
    if (lowerQuery.isEmpty) return results;

    final hasCountry = country.trim().isNotEmpty;
    final hasState = state != null && state.trim().isNotEmpty;
    final stateFilters = hasState 
        ? LocationSearchUtils.expandStateFilter(state).map((s) => s.toLowerCase()).toList() 
        : const <String>[];

    for (final key in box.keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        final loc = _fromJson(jsonStr);
        if (!hasCountry || loc.country.toLowerCase() == country.trim().toLowerCase()) {
          bool stateMatches = !hasState;
          if (hasState) {
            final locStateLower = loc.state.toLowerCase();
            stateMatches = stateFilters.any((s) => locStateLower == s);
          }
          
          if (stateMatches) {
            if (loc.citySearch.contains(lowerQuery) || loc.city.toLowerCase().startsWith(lowerQuery)) {
              results.add(loc);
              if (results.length >= limit) break;
            }
          }
        }
      }
    }
    
    // Sort results to prioritize exact start matches
    results.sort((a, b) {
      final aStartsWith = a.city.toLowerCase().startsWith(lowerQuery);
      final bStartsWith = b.city.toLowerCase().startsWith(lowerQuery);
      if (aStartsWith && !bStartsWith) return -1;
      if (!aStartsWith && bStartsWith) return 1;
      return a.city.compareTo(b.city);
    });
    
    return results;
  }
  
  LocationCollection _fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr);
    final l = LocationCollection();
    l.locationId = map['locationId'] ?? '';
    l.country = map['country'] ?? '';
    l.state = map['state'] ?? '';
    l.city = map['city'] ?? '';
    l.citySearch = map['citySearch'] ?? '';
    l.latitude = map['latitude'] ?? 0.0;
    l.longitude = map['longitude'] ?? 0.0;
    l.timezone = map['timezone'] ?? '';
    return l;
  }
}
