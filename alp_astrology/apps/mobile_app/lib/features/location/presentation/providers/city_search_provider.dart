import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/location_place.dart';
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

    await ref.watch(locationStartupProvider.future);
    return ref.watch(locationRepositoryProvider).searchCities(
          country: query.country,
          state: query.state?.trim().isEmpty == true ? null : query.state?.trim(),
          keyword: keyword,
        );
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
    await ref.watch(locationStartupProvider.future);
    return ref.watch(locationRepositoryProvider).searchCities(
          country: '',
          state: null,
          keyword: trimmed,
        );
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

    await ref.watch(locationStartupProvider.future);
    return ref.watch(locationRepositoryProvider).listCitiesInState(
          country: query.country,
          state: query.state,
        );
  },
);
