import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';
import '../../data/datasources/horoscope_notes_local_datasource.dart';
import '../../data/repositories/horoscope_notes_repository.dart';

final horoscopeNotesLocalDataSourceProvider =
    Provider<HoroscopeNotesLocalDataSource>((ref) {
  return HoroscopeNotesLocalDataSourceImpl(ref.watch(isarDatabaseProvider));
});

final horoscopeNotesRepositoryProvider =
    Provider<HoroscopeNotesRepository>((ref) {
  return HoroscopeNotesRepository(
    ref.watch(horoscopeNotesLocalDataSourceProvider),
  );
});

final horoscopeNotesProvider =
    FutureProvider.family<String?, String>((ref, clientId) async {
  return ref.watch(horoscopeNotesRepositoryProvider).loadNotes(clientId);
});
