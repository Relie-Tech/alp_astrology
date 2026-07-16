import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';

/// Ensures bundled location data is imported on first launch.
final locationStartupProvider = FutureProvider<void>((ref) async {
  final repository = ref.watch(locationRepositoryProvider);
  await repository.ensureSeeded();
});

/// Offline country list.
final countriesProvider = FutureProvider<List<String>>((ref) async {
  await ref.watch(locationStartupProvider.future);
  return ref.watch(locationRepositoryProvider).getCountries();
});

/// Offline states for a country.
final statesProvider = FutureProvider.family<List<String>, String>(
  (ref, country) async {
    if (country.isEmpty) {
      return const [];
    }
    await ref.watch(locationStartupProvider.future);
    return ref.watch(locationRepositoryProvider).getStates(country);
  },
);
