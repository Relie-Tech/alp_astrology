import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';

import '../datasources/horoscope_notes_local_datasource.dart';

/// Isar-backed horoscope notes persistence.
class HoroscopeNotesRepository {
  const HoroscopeNotesRepository(this._dataSource);

  final HoroscopeNotesLocalDataSource _dataSource;

  Future<String?> loadNotes(String clientId) {
    return _dataSource.loadNotes(clientId);
  }

  Future<void> saveNotes({
    required String clientId,
    required String notes,
  }) {
    return _dataSource.saveNotes(clientId: clientId, notes: notes);
  }
}
