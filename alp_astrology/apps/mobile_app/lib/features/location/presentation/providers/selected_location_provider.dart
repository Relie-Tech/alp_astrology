import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/location_place.dart';
import '../../domain/location_search_utils.dart';
import 'location_defaults.dart';

/// Selected birth-place workflow state.
class SelectedLocationState {
  /// Creates [SelectedLocationState].
  const SelectedLocationState({
    this.country,
    this.stateName,
    this.cityQuery = '',
    this.selected,
  });

  /// Selected country.
  final String? country;

  /// Selected state / province.
  final String? stateName;

  /// City search text.
  final String cityQuery;

  /// Confirmed city selection.
  final LocationPlace? selected;

  /// Whether coordinates are ready for calculation.
  bool get hasSelection => selected != null;

  SelectedLocationState copyWith({
    String? country,
    String? stateName,
    String? cityQuery,
    LocationPlace? selected,
    bool clearCountry = false,
    bool clearState = false,
    bool clearSelected = false,
  }) {
    return SelectedLocationState(
      country: clearCountry ? null : (country ?? this.country),
      stateName: clearState ? null : (stateName ?? this.stateName),
      cityQuery: cityQuery ?? this.cityQuery,
      selected: clearSelected ? null : (selected ?? this.selected),
    );
  }
}

/// Country / state / city selection for birth forms.
class SelectedLocationNotifier extends AutoDisposeNotifier<SelectedLocationState> {
  @override
  SelectedLocationState build() => LocationDefaults.initial();

  void selectCountry(String country) {
    state = SelectedLocationState(country: country);
  }

  void selectState(String stateName) {
    state = state.copyWith(
      stateName: LocationSearchUtils.displayStateName(stateName),
      clearSelected: true,
      cityQuery: '',
    );
  }

  void setCityQuery(String query) {
    state = state.copyWith(
      cityQuery: query,
      clearSelected: true,
    );
  }

  void selectCity(LocationPlace place) {
    state = SelectedLocationState(
      country: place.country,
      stateName: LocationSearchUtils.displayStateName(place.state),
      cityQuery: place.city,
      selected: place,
    );
  }

  void clear() {
    state = LocationDefaults.initial();
  }

  /// Pre-fills location filters when editing a saved client.
  void loadFromClient({
    required String country,
    required String stateName,
    required String city,
    double? latitude,
    double? longitude,
    required String timezone,
  }) {
    if (country.trim().isEmpty || city.trim().isEmpty) {
      state = LocationDefaults.initial();
      return;
    }

    final region = stateName.trim();
    final locationId =
        '${country.toLowerCase()}|${region.toLowerCase()}|${city.toLowerCase()}';

    state = SelectedLocationState(
      country: country,
      stateName: region.isEmpty
          ? null
          : LocationSearchUtils.displayStateName(region),
      cityQuery: city,
      selected: LocationPlace(
        locationId: locationId,
        country: country,
        state: region.isEmpty ? '—' : region,
        city: city,
        latitude: latitude ?? 0,
        longitude: longitude ?? 0,
        timezone: timezone,
      ),
    );
  }
}

/// Selected birth place (auto-dispose per form visit).
final selectedLocationProvider =
    NotifierProvider.autoDispose<SelectedLocationNotifier, SelectedLocationState>(
  SelectedLocationNotifier.new,
);
