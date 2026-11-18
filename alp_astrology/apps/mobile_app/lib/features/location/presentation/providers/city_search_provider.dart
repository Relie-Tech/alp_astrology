import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/location_seeder.dart';
import '../../domain/entities/location_place.dart';
import '../../domain/location_search_utils.dart';
import '../../../../app/providers/isar_providers.dart';
import 'countries_provider.dart';

/// City search query parameters.
class CitySearchQuery {
  /// Creates [CitySearchQuery].
  const CitySearchQuery({
    required this.country,
    this.state,
    required this.keyword,
  });

  /// Country filter.
  final String country;

  /// Optional state filter.
  final String? state;

  /// Partial city prefix.
  final String keyword;

  @override
  bool operator ==(Object other) {
    return other is CitySearchQuery &&
        other.country == country &&
        other.state == state &&
        other.keyword == keyword;
  }

  @override
  int get hashCode => Object.hash(country, state, keyword);
}

/// Offline city prefix search results.
final citySearchProvider =
    FutureProvider.family<List<LocationPlace>, CitySearchQuery>(
  (ref, query) async {
    final keyword = query.keyword.trim();
    if (keyword.isEmpty) {
      return const [];
    }

    try {
      await ref.watch(locationStartupProvider.future);
    } catch (e) {
      debugPrint('[citySearchProvider] locationStartup warning: $e');
    }

    try {
      return await ref.watch(locationRepositoryProvider).searchCities(
            country: query.country,
            state: query.state?.trim().isEmpty == true ? null : query.state?.trim(),
            keyword: keyword,
          );
    } catch (e, stack) {
      debugPrint('[citySearchProvider] search error: $e\n$stack');
      return const [];
    }
  },
);

/// Global search across all countries by city name prefix.
final globalCitySearchProvider =
    FutureProvider.family<List<LocationPlace>, String>(
  (ref, keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.length < 2) {
      return const [];
    }

    try {
      await ref.watch(locationStartupProvider.future);
    } catch (e) {
      debugPrint('[globalCitySearchProvider] locationStartup warning: $e');
    }

    try {
      final results = await ref.watch(locationRepositoryProvider).searchCities(
            country: '',
            state: null,
            keyword: trimmed,
          );
      if (results.isNotEmpty) {
        return results;
      }
    } catch (e, stack) {
      debugPrint('[globalCitySearchProvider] search error: $e\n$stack');
    }

    // Direct fallback from in-memory places if available
    final mem = LocationSeeder.inMemoryPlaces;
    if (mem != null && mem.isNotEmpty) {
      final searchKeys = LocationSearchUtils.expandKeywords(trimmed);
      final matched = mem.where((place) {
        final norm = LocationSearchUtils.normalizeToken(place.city);
        return searchKeys.any((k) => norm.startsWith(k));
      }).take(50).toList();
      matched.sort((a, b) => a.city.compareTo(b.city));
      return matched;
    }

    return const [];
  },
);

/// Country + state key for listing all cities in a state.
class StateCitiesQuery {
  const StateCitiesQuery({
    required this.country,
    required this.state,
  });

  final String country;
  final String state;

  @override
  bool operator ==(Object other) {
    return other is StateCitiesQuery &&
        other.country == country &&
        other.state == state;
  }

  @override
  int get hashCode => Object.hash(country, state);
}

/// All cities in the selected state (for dropdown picker).
final citiesInStateProvider =
    FutureProvider.family<List<LocationPlace>, StateCitiesQuery>(
  (ref, query) async {
    if (query.country.isEmpty || query.state.trim().isEmpty) {
      return const [];
    }

    try {
      await ref.watch(locationStartupProvider.future);
    } catch (e) {
      debugPrint('[citiesInStateProvider] locationStartup warning: $e');
    }

    try {
      return await ref.watch(locationRepositoryProvider).listCitiesInState(
            country: query.country,
            state: query.state,
          );
    } catch (e, stack) {
      debugPrint('[citiesInStateProvider] error: $e\n$stack');
      return const [];
    }
  },
);
