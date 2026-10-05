import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/foundation.dart';
import '../../../../app/providers/isar_providers.dart';
import '../../../../core/database/hive_web/horoscope_notes_hive_datasource.dart';
import '../../data/datasources/horoscope_notes_local_datasource.dart';
import '../../data/repositories/horoscope_notes_repository.dart';

final horoscopeNotesLocalDataSourceProvider =
    Provider<HoroscopeNotesLocalDataSource>((ref) {
  if (kIsWeb) return HoroscopeNotesHiveDataSourceImpl();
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
