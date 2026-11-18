import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/location_place.dart';

/// Permanent device storage for user-added custom locations.
abstract final class CustomLocationStorage {
  static const String _key = 'alp_user_custom_locations_v1';

  /// Loads all custom places saved by the user.
  static Future<List<LocationPlace>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_key);
      if (rawList == null || rawList.isEmpty) {
        return const [];
      }

      final places = <LocationPlace>[];
      for (final raw in rawList) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          places.add(
            LocationPlace(
              locationId: map['locationId'] as String,
              city: map['city'] as String,
              state: map['state'] as String,
              country: map['country'] as String,
              latitude: (map['latitude'] as num).toDouble(),
              longitude: (map['longitude'] as num).toDouble(),
              timezone: map['timezone'] as String? ?? 'Asia/Kolkata',
            ),
          );
        } catch (e) {
          debugPrint('[CustomLocationStorage] item parse warning: $e');
        }
      }
      return places;
    } catch (e) {
      debugPrint('[CustomLocationStorage] load error: $e');
      return const [];
    }
  }

  /// Saves a newly added custom place to device preferences.
  static Future<void> save(LocationPlace place) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await load();
      final updated = <LocationPlace>[
        place,
        ...current.where((p) => p.locationId != place.locationId),
      ];

      final rawList = updated.map((p) {
        return jsonEncode({
          'locationId': p.locationId,
          'city': p.city,
          'state': p.state,
          'country': p.country,
          'latitude': p.latitude,
          'longitude': p.longitude,
          'timezone': p.timezone,
        });
      }).toList();

      await prefs.setStringList(_key, rawList);
    } catch (e) {
      debugPrint('[CustomLocationStorage] save error: $e');
    }
  }

  /// Removes a custom location.
  static Future<void> remove(String locationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await load();
      final updated = current.where((p) => p.locationId != locationId).toList();

      final rawList = updated.map((p) {
        return jsonEncode({
          'locationId': p.locationId,
          'city': p.city,
          'state': p.state,
          'country': p.country,
          'latitude': p.latitude,
          'longitude': p.longitude,
          'timezone': p.timezone,
        });
      }).toList();

      await prefs.setStringList(_key, rawList);
    } catch (e) {
      debugPrint('[CustomLocationStorage] remove error: $e');
    }
  }
}

