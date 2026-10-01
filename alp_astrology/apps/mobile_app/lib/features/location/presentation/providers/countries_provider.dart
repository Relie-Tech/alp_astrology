import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';
import '../../data/repositories/location_repository_local.dart';

/// Ensures country/state index is ready (bundled asset — fast).
final locationIndexProvider = FutureProvider<void>((ref) async {
  final repository = ref.watch(locationRepositoryProvider);
  if (repository is LocationRepositoryLocal) {
    await repository.ensureIndexReady();
    return;
  }
  await repository.ensureSeeded();
});

/// Ensures city database is imported (slow on first launch).
final locationStartupProvider = FutureProvider<void>((ref) async {
  // Index first so pickers unlock immediately.
  await ref.watch(locationIndexProvider.future);
  final repository = ref.watch(locationRepositoryProvider);
  await repository.ensureSeeded();
});

/// Offline country list.
final countriesProvider = FutureProvider<List<String>>((ref) async {
  await ref.watch(locationIndexProvider.future);
  return ref.watch(locationRepositoryProvider).getCountries();
});

/// Offline states for a country.
final statesProvider = FutureProvider.family<List<String>, String>(
  (ref, country) async {
    if (country.isEmpty) {
      return const [];
    }
    await ref.watch(locationIndexProvider.future);
    return ref.watch(locationRepositoryProvider).getStates(country);
  },
);
